function [strat_data] = find_strat_data(data,strat)


check=find(~cellfun(@isempty,regexpi(data.Properties.VariableNames,'group')));
types = varfun(@class, data, 'OutputFormat', 'cell');
strat_type=class(strat);

for n=1:numel(check) 

    if strcmp(strat_type,types{check(n)})
        num_equals=nnz(~cellfun(@isempty,regexpi(data{:,check(n)},strat)));
        idx=~cellfun(@isempty,regexpi(data{:,check(n)},strat));
        if num_equals>0
            strat_data=data(idx,:);
        end
    end

end

end