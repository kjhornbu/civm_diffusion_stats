function [nway_analysis_set,nway_analysis_set_keeper] = date_time_convert(nway_analysis_set,convert_Col)
%% convert datetime with the issues in data to a correct string value.

nway_analysis_set_keeper=nway_analysis_set;

for m=1:numel(convert_Col)
    [a,~,c]=unique(nway_analysis_set{convert_Col(m)});

    for n=1:numel(a)

        temp=a{n};

        YEAR=temp(end-3:end);
        MD=temp(1:end-4);

        if numel(MD)==4
            % 4 means there is MM DD
            M=MD(1:2);
            D=MD(3:4);
        elseif numel(MD)==3
            % 3 Means either M DD or MM D
            %first separate out the M term
            Mtemp=MD(1:2);
            if str2double(Mtemp)<12
                % MM D
                M=MD(1:2);
                D=MD(3);
            else
                % M DD
                M=MD(1);
                D=MD(2:3);
            end
        elseif numel(MD)==2
            % 2 Means M D
            M=MD(1);
            D=MD(2);
        end

        t = datetime(str2double(YEAR),str2double(M),str2double(D),'Format', 'yyyyMMdd');

        replace_analysis(c==n,1)=t;
    end
    nway_analysis_set{convert_Col(m)}=string(replace_analysis);
end

end