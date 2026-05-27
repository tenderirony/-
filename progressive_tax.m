function tax = progressive_tax(income, params)
%PROGRESSIVE_TAX Smooth progressive tax schedule.

avg_income = mean(income) + eps;
relative_income = income ./ avg_income;
rate = params.base_tax_rate + params.tax_progressivity .* ...
    (relative_income ./ (1 + relative_income));
tax = max(0, rate .* income);
end
