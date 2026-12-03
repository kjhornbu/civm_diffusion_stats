function [] = generate_summary_ppts_manova(summary_dir,Paths_Pval,opts)

%studyID,user,connectome_outputs,pval_threshold,studymodel,configuration_struct)

%opts.studyID,opts.user,opts.connectome_outputs,opts.pvalThreshold,studymodel,configuration_struct)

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

    % Get the data for figures we need to compile for (only group effects) -- in the
    % real name of the data

    all_in_model=opts.statistical_model.model_table.Properties.VariableNames;
    key_effect_idx=~cellfun(@isempty,opts.statistical_model.test_criteria.GROUP);
    key_effect_positionidx=find(key_effect_idx);
    key_effect_name=opts.statistical_model.test_criteria.Column_Names(key_effect_idx);

    for idx_group=1:numel(key_effect_name)
        key_effect_number(idx_group)=str2double(opts.statistical_model.test_criteria.GROUP(key_effect_positionidx(idx_group)));

    end

    %find all instances where those effects were used (main or interaction)
    for n=1:numel(key_effect_name)
        select_idx(:,n)=~cellfun(@isempty,regexpi(all_in_model,key_effect_name(n)));
        effect_in_model_idx(:,n)=configuration_struct.model_table.(key_effect_name{n});
    end

    %% Add in Global Results -- MDS plot -- needs to be prettier?
    global_mds=civm_read_table(fullfile(summary_dir,opts.connectome_outputs{n},'Global_MDS_0000.csv'));

    for stratification=1:height(strat)
        % Grab the stratification!
        if strcmp(strat{stratification},'-')
            ppt_identity={opts.studyID,opts.statistical_model.wilkinson_notation};
        else
            ppt_identity={opts.studyID,opts.statistical_model.wilkinson_notation,strat{stratification}};
        end



    end

end


%% Start Powerpoint
f_info=dir(folder_path);
if ~isempty(f_info)
    summary_date=datetime(f_info.date);
else
    summary_date=now;
end

ppt_name_components={opts.studyID,'Summary_MANOVA',datestr(summary_date,'yyyy-mm-dd')};
omni_analysis_ppt_summary_file=fullfile(folder_path,[strjoin(ppt_name_components,'_'), '.pptx']);

code_dir=fileparts(mfilename('fullpath'));
template_file=fullfile(code_dir,'mlreportgen_scalar_analysis.pptx');

if exist(template_file,'file')
    ppt = Presentation(omni_analysis_ppt_summary_file,template_file);
else
    warning('Missing template %s, using default',template_file);
    ppt = Presentation(omni_analysis_ppt_summary_file);
end

    open(ppt);

for n=1:numel(opts.connectome_outputs)

    %% Add Title Slide

    [slidepointer] = title_slide_setup(ppt,ppt_identity,opts.user);

    %Find data index
    idx=~cellfun(@isempty,regexpi(Paths_Pval.(opts.connectome_outputs{n}).name,'[Aa]ll'));
    pos_idx=find(idx);

    %% Global
    %% Add in Global Results -- Pval -> Make an MANOVA Table?

    %open the global pval stats
    global_pval_table=civm_read_table(Paths_Pval.(opts.connectome_outputs{n}).global{pos_idx});
    [slidepointer]=make_global_pval_suummary_table(ppt,global_pval_table);

    %% Add in Global Results -- MDS plot -- needs to be prettier?

    global_mds=civm_read_table(fullfile(summary_dir,opts.connectome_outputs{n},'Global_MDS_0000.csv'))
    for pick=1:numel(pick_name)

    end
    
    %% Regional
    regional_pval_table=civm_read_table(Paths_Pval.(opts.connectome_outputs{n}).regional{pos_idx});
    [slidepointer] = make_regional_pval_summary(ppt,opts.statistical_model.wilkinson_notation,regional_pval_table,pvalue_type,opts.pvalThreshold);

    for sov=1:n
        %% Add in Regional Results -- 1 remove?

        %% list off regions that have 1 remove at highest level?
    end
end
end