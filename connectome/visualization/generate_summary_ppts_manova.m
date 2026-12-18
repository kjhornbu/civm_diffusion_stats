function [] = generate_summary_ppts_manova(summary_dir,Paths_Pval,opts)

%studyID,user,connectome_outputs,pval_threshold,studymodel,configuration_struct)

%opts.studyID,opts.user,opts.connectome_outputs,opts.pvalThreshold,studymodel,configuration_struct)

%Color and Shape Setup for a 4 level system. Would need more if have more.
face_color=[0.4660 0.6740 0.188;...
    1 1 1;...
    0.8353, 0.3686, 0.0000;...
    1 1 1];
edge_color=[1 1 1;...
    0.4940 0.1840 0.5560;...
    1 1 1;...
    0.0000, 0.4471, 0.6980];
shape={'o','o', 's' 's'};

%% Preliminareies
import mlreportgen.ppt.*;
fig_dir_name='summary';
pvalue_type='pval_BH';

for n=1:numel(opts.connectome_outputs)

    % Since Omni-Manova considers all stratification at the same time, we
    % are making it into an over arching foldering within the omni-manova
    % process

    folder_path=fullfile(summary_dir,opts.connectome_outputs{n},fig_dir_name);
    if ~exist(folder_path,'dir')
        mkdir(folder_path);
    end

    temp_Path_Lookup=Paths_Pval.(opts.connectome_outputs{n});
    [strat,~,~]=unique(temp_Path_Lookup.stratification);

    %% Start Powerpoint
    f_info=dir(folder_path);
    if ~isempty(f_info)
        temp=f_info.date;
        summary_date=datetime(temp);
    else
        summary_date=now;
    end

    ppt_name_components={opts.studyID,'Summary_MANOVA',datestr(summary_date,'yyyy-mm-dd')};
    omni_analysis_ppt_summary_file=fullfile(folder_path,[strjoin(ppt_name_components,'_'), '.pptx']);

    code_dir=fileparts(mfilename('fullpath'));
    template_file=fullfile(code_dir,'mlreportgen_connectome_analysis.pptx');

    if exist(template_file,'file')
        ppt = Presentation(omni_analysis_ppt_summary_file,template_file);
    else
        warning('Missing template %s, using default',template_file);
        ppt = Presentation(omni_analysis_ppt_summary_file);
    end

    open(ppt);

    % Get the data for figures we need to compile for (only group effects) -- in the
    % real name of the data

    all_in_model=opts.statistical_model.model_table.Properties.VariableNames;
    key_effect_idx=~cellfun(@isempty,opts.statistical_model.test_criteria.GROUP);
    key_effect_positionidx=find(key_effect_idx);
    key_effect_name=opts.statistical_model.test_criteria.Column_Names(key_effect_idx);

    for idx_group=1:numel(key_effect_name)
        key_effect_number(idx_group)=str2double(opts.statistical_model.test_criteria.GROUP(key_effect_positionidx(idx_group)));
    end

    global_mds=civm_read_table(fullfile(summary_dir,opts.connectome_outputs{n},'Global_MDS_0000.csv'));

    for stratification=1:height(strat)
        %% Grab the stratification!
        if strcmp(strat{stratification},'-')
            ppt_identity={opts.studyID,opts.connectome_outputs{n},opts.statistical_model.wilkinson_notation};
            stratification_name={};
            strat_data=global_mds;
        else
            ppt_identity={opts.studyID,opts.connectome_outputs{n},opts.statistical_model.wilkinson_notation,strat{stratification}};
            keyboard; % Need to actually put the group1 etc here not the term we are stratifying on because we are messing up by doing that?
            stratification_name=strat{stratification};
            [strat_data] = find_strat_data(global_mds,strat{stratification});
        end

        %% Add Title Slide
        if stratification==1
            [slidepointer] = title_slide_setup(ppt,ppt_identity,opts.user);
        end

        %Find data index
        idx=~cellfun(@isempty,regexpi(Paths_Pval.(opts.connectome_outputs{n}).name,'[Aa]ll'));
        pos_idx=find(idx);

        %% Add in Global Results -- MDS plot -- needs to be prettier?
       
        for group_num=1:numel(key_effect_number)
            filter_field=strcat('group',num2str(key_effect_number(group_num)));

            [value,~,idx]=unique(strat_data.(filter_field));
            
            [output,s_X] = centroid_2_centroid(strat_data,list2cell(filter_field),{});

            f=figure;
            set(gcf,'PaperUnits', 'inches','PaperPosition',[0 0 1 1]*3.3*(72/96));
            set(gca, 'fontsize',6*(72/96));
            hold on
            box on

            for data_selection=1:numel(value)
                temp_data=strat_data(idx==data_selection,:);
                if nnz(face_color(data_selection,:)==1)
                    plot(temp_data.X1/s_X(1),temp_data.X2/s_X(2),shape{data_selection},'MarkerEdgeColor',edge_color(data_selection,:),'MarkerSize',6);
                else
                    plot(temp_data.X1/s_X(1),temp_data.X2/s_X(2),shape{data_selection},'MarkerFaceColor',face_color(data_selection,:),'MarkerEdgeColor',edge_color(data_selection,:),'MarkerSize',6);
                end
            end

            for data_selection=1:numel(value)
                plot(output.scaled_X1_mean(data_selection),output.scaled_X2_mean(data_selection),'k*');
            end

            for data_selection=1:numel(value)-1
                plot([output.scaled_X1_mean(data_selection) output.scaled_X1_mean(data_selection+1)],[output.scaled_X2_mean(data_selection) output.scaled_X2_mean(data_selection+1)],'k',LineWidth=2);
            end

            legend(value,'Location','northoutside','Orientation','horizontal')

            title(sprintf('%0.2f',output.scaled_distance(1)))

            xlabel('STD Dev Dim 1');
            ylabel('STD Dev Dim 2');

            if isempty(stratification_name)
                fig_save{group_num}=fullfile(folder_path,strcat(filter_field,'_2D_MDS_0000'));
            else
                fig_save{group_num}=fullfile(folder_path,strcat(filter_field,'_',stratification_name,'_2D_MDS_0000'));
            end

            axis([-3 3 -3 3]);

            print(f,strcat(fig_save{group_num},'.svg'),'-dsvg','-vector');
            print(f,strcat(fig_save{group_num},'.png'),'-dpng','-r600');

            %% Global
            %grab the image of the MDS plot from Group1 and plot the side by side
            %comparision of Global pvalues with/without large effects.

            if isempty(stratification_name)
                compare_image={strcat(fig_save{1},'.png'),fullfile(summary_dir,opts.connectome_outputs{n},'png','Global_SignificantSource_Significant+LargeEffectSource.png')};
            else
                compare_image={strcat(fig_save{1},'.png'),fullfile(summary_dir,opts.connectome_outputs{n},stratification_name,'png','Global_SignificantSource_Significant+LargeEffectSource.png')};
            end

            [slidepointer] = global_summary_slide_setup(ppt,stratification_name,compare_image);

            %% Regional
            % for each s
            regional_pval_table=civm_read_table(Paths_Pval.(opts.connectome_outputs{n}).regional{pos_idx});

            if isempty(stratification_name)
                compare_image={fullfile(summary_dir,opts.connectome_outputs{n},'png','Regional_Significant+LargeEffectSource.png')};
            else
                compare_image={fullfile(summary_dir,opts.connectome_outputs{n},stratification_name,'png','Regional_Significant+LargeEffectSource.png')};
            end

            [slidepointer] = make_regional_pval_summary(ppt,stratification_name,opts.statistical_model.wilkinson_notation,compare_image,regional_pval_table,pvalue_type,opts.pvalThreshold);
        
            %each model variable slide
        
        end
    end
end
close(ppt);
end