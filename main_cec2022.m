clc
clear all
close all
% 添加算法路径
addpath('优化算法');
addpath('各种测试集');
%% 初始化参数
params = initialize_parameters();
%% 主循环
results = run_benchmark(params);
%% 写出文件
write_results(params, results);

% 初始化参数函数
function params = initialize_parameters()
    params.nPop = 30; % 种群数
    params.Max_iter = 1000; % 最大迭代次数
    params.dim = 10; % 可选 10, 20
    % 运行p个函数,% 循环运行q次（p为测试函数数量、q为循环运行的次数）
    params.p = 12;   %最大为12个函数
    params.q = 30;

    % Excel数据存储路径
    params.rawdata = 'cec2022result\未处理前的完整数据\cec2022完整数据.xlsx';   %完整数据，未处理过
    params.filename = 'cec2022result\cec2022-10.xlsx';           % 处理后的数据
    params.filenamepvalue = 'cec2022result\P值\P_value2022.xlsx';      % 输出p值路径
    params.filepathFriedman = "cec2022result\含排名的平均值数据\含排名的平均值数据.xlsx";       %运行时间保存路径

    % 图片保存路径
    params.dpi = 300;                      %全局图片dpi设置
    params.save_path = 'cec2022result\figure';            %收敛图保存路径
    params.save_path_box = 'cec2022result\箱线图';         %箱线图保存路径
    params.save_path_bar = "cec2022result\运行时间";       %运行时间保存路径

    % 箱线图和收敛图选项
    params.box = 1;
    params.pict = 1;

    % 算法列表
    params.algorithms = {'IDOA','DOA','IDWPSO','ALSHADE','GWOCS','Clb_GWO','L_SHADE_cnEpSin','MSCPSO'};
    params.colors = {
        '#329D9C', '#51cb86', '#569dab', '#56C596', '#57a45d', '#5AA7A7', '#60b393', '#657D81', ...
        '#69b368', '#6d7cba', '#706364', '#7BE495', '#85CBCC', '#879259', '#8d59ad', '#9467bf', ...
        '#96D7C6', '#96bdca', '#A7D676', '#A8DEE0', '#BAC94A', '#CFF4D2', '#F9E2AE', '#FBC78D', ...
        '#a15e5c', '#a395a7', '#a89e61', '#a9828b', '#ada58b', '#ae875f', '#af7587', '#af8982', ...
        '#af965a', '#b76688', '#b87359', '#b970af', '#ba7563', '#c15890', '#c4b87b', '#c5c2b2'
    };

    % 运行时间柱状图配色方案
    n_colors = 40;  % 颜色数量
    params.colorbar = rand(n_colors, 3);  % 随机生成 40 种不同的颜色，每个颜色由RGB三元组表示

end

% 主循环函数
function results = run_benchmark(params)
    % Initialize results storage
    a = {'Function'};
    results.results = [a, params.algorithms];
    results.results_pvalue = [a, params.algorithms];
    results.results_value = {};
    results.results_Friedamn = [a, params.algorithms];
    for x = 1:params.p
        % 初始化各算法的结果存储变量
        for i = 1:length(params.algorithms)
            algorithm = params.algorithms{i};
            eval([algorithm '_Best_score_all = [];']);
            eval([algorithm '_cg_curve_all = [];']);
            eval([algorithm '_time = [];']);
        end
        
        for j = 1:params.q
            %% 选择函数      
            Function_name = x; % 函数名： 1 - 30
            [lb, ub, dim, fobj] = Get_cec2022_details(Function_name, params.dim);
            %% 
            % HL_SHADE_cnEpSin
           % IDOA
            t_start_IDOA = tic;  % 开始计时tic
            [IDOA_Best_score,IDOA_Best_pos,IDOA_cg_curve]=IDOA(params.nPop,params.Max_iter,lb,ub,dim,fobj);
            IDOA_time(j,:) = toc(t_start_IDOA);  % 结束计时并记录时间
            display(['The best optimal value of the objective function found by IDOA  for F' num2str(Function_name),' is : ', num2str(IDOA_Best_score)]);
            fprintf ('Best solution obtained by IDOA: %s\n', num2str(IDOA_Best_pos,'%e  '));  
            IDOA_Best_score_all(j, :) = IDOA_Best_score;
            IDOA_cg_curve_all(j, :) = IDOA_cg_curve;

            % DOA
            t_start_DOA = tic;  % 开始计时tic
            [DOA_Best_score,DOA_Best_pos,DOA_cg_curve]=DOA(params.nPop,params.Max_iter,lb,ub,dim,fobj);
            DOA_time(j,:) = toc(t_start_DOA);  % 结束计时并记录时间
            display(['The best optimal value of the objective function found by DOA  for F' num2str(Function_name),' is : ', num2str(DOA_Best_score)]);
            fprintf ('Best solution obtained by DOA: %s\n', num2str(DOA_Best_pos,'%e  ')); 
            DOA_Best_score_all(j, :) = DOA_Best_score;
            DOA_cg_curve_all(j, :) = DOA_cg_curve;

            % IDWPSO（火鹰优化算法）
            t_start_IDWPSO = tic;  % 开始计时tic
            [IDWPSO_Best_score,IDWPSO_Best_pos,IDWPSO_cg_curve]=IDWPSO(params.nPop,params.Max_iter,lb,ub,dim,fobj);
            IDWPSO_time(j,:) = toc(t_start_IDWPSO);  % 结束计时并记录时间
            display(['The best optimal value of the objective function found by IDWPSO  for F' num2str(Function_name),' is : ', num2str(IDWPSO_Best_score)]);
            fprintf ('Best solution obtained by IDWPSO: %s\n', num2str(IDWPSO_Best_pos,'%e  '));  
            IDWPSO_Best_score_all(j, :) = IDWPSO_Best_score;
            IDWPSO_cg_curve_all(j, :) = IDWPSO_cg_curve;

            % ALSHADE（灰狼优化算法）
            t_start_ALSHADE = tic;  % 开始计时tic
            [ALSHADE_Best_score,ALSHADE_Best_pos,ALSHADE_cg_curve]=ALSHADE(params.nPop,params.Max_iter,lb,ub,dim,fobj);
            ALSHADE_time(j,:) = toc(t_start_ALSHADE);  % 结束计时并记录时间
            display(['The best optimal value of the objective function found by ALSHADE  for F' num2str(Function_name),' is : ', num2str(ALSHADE_Best_score)]);
            fprintf ('Best solution obtained by ALSHADE: %s\n', num2str(ALSHADE_Best_pos,'%e  ')); 
            ALSHADE_Best_score_all(j, :) = ALSHADE_Best_score;
            ALSHADE_cg_curve_all(j, :) = ALSHADE_cg_curve;

            % GWOCS
            t_start_GWOCS = tic;  % 开始计时tic
            [GWOCS_Best_score,GWOCS_Best_pos,GWOCS_cg_curve]=GWOCS(params.nPop,params.Max_iter,lb,ub,dim,fobj);
            GWOCS_time(j,:) = toc(t_start_GWOCS);  % 结束计时并记录时间
            display(['The best optimal value of the objective function found by GWOCS  for F' num2str(Function_name),' is : ', num2str(GWOCS_Best_score)]);
            fprintf ('Best solution obtained by GWOCS: %s\n', num2str(GWOCS_Best_pos,'%e  ')); 
            GWOCS_Best_score_all(j, :) = GWOCS_Best_score;
            GWOCS_cg_curve_all(j, :) = GWOCS_cg_curve;

             % GWOCS
            t_start_Clb_GWO = tic;  % 开始计时tic
            [Clb_GWO_Best_score,Clb_GWO_Best_pos,Clb_GWO_cg_curve]=Clb_GWO(params.nPop,params.Max_iter,lb,ub,dim,fobj);
            Clb_GWO_time(j,:) = toc(t_start_Clb_GWO);  % 结束计时并记录时间
            display(['The best optimal value of the objective function found by Clb_GWO  for F' num2str(Function_name),' is : ', num2str(Clb_GWO_Best_score)]);
            fprintf ('Best solution obtained by Clb_GWO: %s\n', num2str(Clb_GWO_Best_pos,'%e  ')); 
            Clb_GWO_Best_score_all(j, :) = Clb_GWO_Best_score;
            Clb_GWO_cg_curve_all(j, :) = Clb_GWO_cg_curve;

             % GWOCS
            t_start_L_SHADE_cnEpSin = tic;  % 开始计时tic
            [L_SHADE_cnEpSin_Best_score,L_SHADE_cnEpSin_Best_pos,L_SHADE_cnEpSin_cg_curve]=L_SHADE_cnEpSin(params.nPop,params.Max_iter,lb,ub,dim,fobj);
            L_SHADE_cnEpSin_time(j,:) = toc(t_start_L_SHADE_cnEpSin);  % 结束计时并记录时间
            display(['The best optimal value of the objective function found by L_SHADE_cnEpSin  for F' num2str(Function_name),' is : ', num2str(L_SHADE_cnEpSin_Best_score)]);
            fprintf ('Best solution obtained by L_SHADE_cnEpSin: %s\n', num2str(L_SHADE_cnEpSin_Best_pos,'%e  ')); 
            L_SHADE_cnEpSin_Best_score_all(j, :) = L_SHADE_cnEpSin_Best_score;
            L_SHADE_cnEpSin_cg_curve_all(j, :) = L_SHADE_cnEpSin_cg_curve;

             % GWOCS
            t_start_MSCPSO = tic;  % 开始计时tic
            [MSCPSO_Best_score,MSCPSO_Best_pos,MSCPSO_cg_curve]=MSCPSO(params.nPop,params.Max_iter,lb,ub,dim,fobj);
            MSCPSO_time(j,:) = toc(t_start_MSCPSO);  % 结束计时并记录时间
            display(['The best optimal value of the objective function found by MSCPSO  for F' num2str(Function_name),' is : ', num2str(MSCPSO_Best_score)]);
            fprintf ('Best solution obtained by MSCPSO: %s\n', num2str(MSCPSO_Best_pos,'%e  ')); 
            MSCPSO_Best_score_all(j, :) = MSCPSO_Best_score;
            MSCPSO_cg_curve_all(j, :) = MSCPSO_cg_curve;

    
                     %% 写出数据
            % Define the function name
            functionIndex = Function_name;
            results.results_value{end+1, 1} = functionIndex;
            for i = 1:length(params.algorithms)
                algorithm = params.algorithms{i};
                results.results_value{end, i+1} = eval([algorithm '_Best_score']);
            end
        end

        %% 将各算法的结果保存到results结构体中
        for i = 1:length(params.algorithms)
            algorithm = params.algorithms{i};
            results.(algorithm).Best_score_all = eval([algorithm '_Best_score_all']);
            results.(algorithm).cg_curve_all = eval([algorithm '_cg_curve_all']);
            results.(algorithm).time = eval([algorithm '_time']);
        end

        %% 计算平均时间并绘制柱状图
       plot_execution_time(params, results, Function_name);

        %% 计算统计量并保存结果
        results = compute_statistics(params, results, Function_name);

        %% 计算P值并保存结果
        results = compute_pvalues(params, results, Function_name);

        %% 绘制收敛曲线
        plot_convergence_curve(params, results, Function_name);

        %% 绘制箱线图
        plot_boxplot(params, results, Function_name);
    end
end

% 计算统计量函数
function results = compute_statistics(params, results, Function_name)
    statistics = {'最小值', '平均值', '标准差', '最差值', '中位数'};
    for stat_idx = 1:length(statistics)
        functionIndex = [statistics{stat_idx} ' F' num2str(Function_name)];
        results.results{end + 1, 1} = functionIndex;
        if stat_idx == 2
            results.results_Friedamn{end + 1, 1} = functionIndex;
        end

        for i = 1:length(params.algorithms)
            algorithm = params.algorithms{i};
            switch stat_idx
                case 1 % 最小值
                    results.results{end, i + 1} = min(results.(algorithm).Best_score_all);
                case 2 % 平均值
                    results.results{end, i + 1} = mean(results.(algorithm).Best_score_all);
                    disp(['The mean value by ' algorithm ' for F' num2str(Function_name) ' is: ' num2str(results.results{end, i + 1})]);
                     results.results_Friedamn{end, i + 1} = mean(results.(algorithm).Best_score_all);
                case 3 % 标准差
                    results.results{end, i + 1} = std(results.(algorithm).Best_score_all);
                case 4 % 最差值
                    results.results{end, i + 1} = max(results.(algorithm).Best_score_all);
                case 5 % 中位数
                    results.results{end, i + 1} = median(results.(algorithm).Best_score_all);
            end
        end
    end
end

% 计算P值函数
function results = compute_pvalues(params, results, Function_name)
    functionIndex = ['F' num2str(Function_name)];
    results.results_pvalue{end+1, 1} = functionIndex;
    for i = 1:length(params.algorithms)
        algorithm = params.algorithms{i};
        group1 = results.(algorithm).Best_score_all;
        z = results.(params.algorithms{1}).Best_score_all; % 与第一个算法比较
        [p_value, ~] = ranksum(z, group1);
        results.results_pvalue{end, i+1} = p_value;
        fprintf('---第F%d个测试函数', Function_name);
        fprintf('列 %d 与列 %d 的Wilcoxon秩和检验的P值: %1.10e\n', 1, i, p_value);
    end
end

% 绘制执行时间柱状图函数
function plot_execution_time(params, results, Function_name)
    avg_times = zeros(1, length(params.algorithms));  % 预分配平均时间数组
    for i = 1:length(params.algorithms)
        algorithm = params.algorithms{i};
        avg_times(i) = mean(results.(algorithm).time);
    end

   %% 绘制柱状图
    figure;
    b = bar(avg_times);  % 绘制柱状图
    b.FaceColor = 'flat';  % 设置为 flat 模式

    % 使用循环为每个柱子分配颜色
    for k = 1:length(avg_times)
        b.CData(k, :) = params.colorbar(k, :);  % 循环分配颜色
    end

    % 全局图表设置
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 12, 'LineWidth', 1.0);  % 字体设置
    set(gca, 'xticklabel', params.algorithms);  % 设置x轴标签

    % 关闭网格
    grid off;

    % 添加标题和轴标签
    title('Average Execution Time for Different Algorithms', 'FontSize', 16, 'FontWeight', 'bold');
    xlabel('Algorithms', 'FontSize', 14);
    ylabel('Average Time (seconds)', 'FontSize', 14);

    % 设置柱子的宽度和透明度
    b.BarWidth = 0.5;  % 调整柱子的宽度
    alpha(b, 0.5);    % 设置透明度为85%

    % 在每个柱子上添加平均时间文本标签
    for i = 1:length(params.algorithms)
        algorithm = params.algorithms{i};
        avg_time = avg_times(i);
        % 四舍五入到小数点后两位
        avg_time_rounded = round(avg_time, 2);
        % 计算文本标签的位置
        x_pos = i;
        y_pos = avg_times(i) + 0.001;  % 稍微高于柱子顶部
        % 添加文本标签
        text(x_pos, y_pos, num2str(avg_time_rounded), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 10);
    end

    % Export the file...
    filename_prefix = ['F' num2str(Function_name)];
    % Save as PNG with DPI set to params.dpi
    png_filename = fullfile(params.save_path_bar, [filename_prefix, '.png']);
    print(gcf, png_filename, '-dpng', ['-r' num2str(params.dpi)]);
    disp('---完成执行时间柱状图绘制----');
    pause(2);
    close all;
end

% 绘制收敛曲线函数
function plot_convergence_curve(params, results, Function_name)
    styles = {'-', '--', '-.','-', '--', '-.','-', '--', '-.','-', '--', '-.'};   
    figure('Position', [100, 100, 800, 600]/2.54, 'PaperPositionMode', 'auto', 'Renderer', 'painters');
    for i = 1:length(params.algorithms)
        algorithm = params.algorithms{i};
        if strcmp(algorithm, 'IDOA')
            % IDOA的曲线设置为特殊颜色
            semilogy(mean(results.(algorithm).cg_curve_all), 'Color', '#FFA500', 'LineWidth',1.5);
        else
            semilogy(mean(results.(algorithm).cg_curve_all),'Color',params.colors{i},'LineWidth',1,'LineStyle', styles{i});
        end
        hold on
    end
    % xlabel('Iteration');
    % ylabel('Best score obtained so far');
      xlabel('Iteration', 'FontSize', 3); % 设置x轴标签字体大小为12
     ylabel('Best score obtained so far', 'FontSize', 3); % 设置y轴标签字体大小为12
    title(['CEC-2022  F' num2str(Function_name)])
    %legend(params.algorithms, 'Location', 'southoutside', 'Orientation', 'vertical', 'NumColumns', 3);
      hLegend = legend(params.algorithms, 'Location', 'southoutside', 'Orientation', 'vertical', 'NumColumns', 3);
   set(hLegend, 'FontSize', 3); % 您可以根据需要调整字体大小


    axis tight
    grid off
    box on
    set(gca,'LineWidth',0.25);
    axis tight
    ax = gca;
    ax.YMinorTick = 'off';
    set(gca,'GridLineStyle',':','GridColor',[175,225,218]/255,'GridAlpha',0.25)
    set(gca,'FontSize',3,'FontName','Times New Roman','LineWidth',0.25);
    % 设置全局字体为新罗马
    set(groot, 'DefaultTextFontName', 'Times New Roman');
    set(groot, 'DefaultAxesFontName', 'Times New Roman');
    set(groot, 'DefaultLegendFontName', 'Times New Roman');
    % 设置字体大小为8
    set(groot, 'DefaultAxesFontSize', 3);
    set(groot, 'DefaultLegendFontSize', 3);
   
    
    % 设置文件路径
    filename_prefix = ['' num2str(Function_name) '(Dim=' num2str(params.dim) ')'];

    % 保存图像
    png_filename = fullfile(params.save_path, [filename_prefix, '.png']);
    print(gcf, png_filename, '-dpng', ['-r' num2str(params.dpi)]);
    disp('收敛曲线已成功保存为 PNG 文件。');
    close all;
end

% 绘制箱线图函数
function plot_boxplot(params, results, Function_name)
    data = results.results_value;
    % Set the axis line width
    ax = gca;
    ax.LineWidth = 0.25;

    % 提取当前函数的数据
    condition = cell2mat(data(:, 1)) == Function_name;
    data_1 = cell2mat(data(condition, 2:end));

    % Create a boxplot
    figure;
    boxplot((data_1), 'Labels', params.algorithms);

    % Set custom colors for each box
    custom_colors = lines(size(data_1, 2)); % You can replace 'lines' with any colormap
    h = findobj(gca, 'Tag', 'Box');
    for i = 1:numel(h)
        patch(get(h(i), 'XData'), get(h(i), 'YData'), custom_colors(i, :), 'FaceAlpha', 0.25);
    end

    % Set boxplot line width to 0.5
    h = findobj(gca, 'Tag', 'Box');
    set(h, 'LineWidth', 0.1);
    set(gca, 'LineWidth', 0.25);

    % Set other plot properties
    set(gca, 'GridLineStyle', ':', 'GridColor', [175,225,218]/255, 'GridAlpha', 0.25);
    set(gca, 'FontSize', 8, 'FontName', 'Times New Roman', 'LineWidth', 0.25);
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);

    % Set figure size to 10x8cm
    set(gcf, 'Units', 'centimeters', 'Position', [0, 0, 8, 6]);

    title(['CEC 2022 F' num2str(Function_name)])
    ylabel('Fitness Values');
    hold on 
    set(gca, 'LineWidth', 0.25);

    % Add significance markers
    for i = 1:length(params.algorithms)
        [sig_test_result(i), ~] = ranksum(data_1(:,1), data_1(:,i));
        if sig_test_result(i) <= 0.05
            hold on;
            text(i, max(max((data_1))), '*', 'FontSize', 12, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top','Color', '#FFB03B');
        end
    end
    hold off;

    % Export the file...
    filename_prefix = ['F' num2str(Function_name)];

    % Save as PNG with DPI set to params.dpi
    png_filename = fullfile(params.save_path_box, [filename_prefix, '.png']);
    print(gcf, png_filename, '-dpng', ['-r' num2str(params.dpi)]);
    disp('---完成箱线图绘制----');
    fprintf('第 %d 张\n', Function_name);
    pause(3);
    close all;
end

% 写出结果函数
function write_results(params, results)
    %% 整理结果数据
    results_value = [ {'Function'}, params.algorithms; results.results_value ];
    %% 写出文件
    disp("测试函数的处理后数据已写出")
    xlswrite(params.rawdata, results_value);

    disp("测试函数的处理后数据已写出")
    xlswrite(params.filename, results.results);

    disp("循环计算Wilcoxon秩和检验的P值数据已写出")
    xlswrite(params.filenamepvalue, results.results_pvalue);

    disp('Friedman均值排名')

    % 调用封装的函数，计算Friedman均值排名
    results.data_Friedman = computeFriedmanRanks(results.results_Friedamn);
    
    % 输出结果
    disp('含Friedman均值排名的均值数据已写出:');
    xlswrite(params.filepathFriedman, results.data_Friedman);
    fclose('all'); % 关闭所有已打开的文件
    close all
end

function data_Friedman = computeFriedmanRanks(results_Friedamn)
    % 计算Friedman均值排名，并返回带有均值排名和最终整数排名的数据
    % 数据输入
    data_Friedman = cell2mat(results_Friedamn(2:end,2:end));
    % 计算各行的排名
    ranks = tiedrank(data_Friedman')';  % 对每一行的数据单独进行排名
    % 计算每列的均值排名
    meanRanks = mean(ranks);
    % 对均值排名进行排序并生成最终整数排名
    [~, sortedIndices] = sort(meanRanks);  % 对均值排名进行排序，获取排序索引
    finalRanks = zeros(1, length(meanRanks));  % 初始化最终排名数组
    rank = 1;  % 初始化排名值
    for i = 1:length(sortedIndices)
        if i > 1 && meanRanks(sortedIndices(i)) == meanRanks(sortedIndices(i-1))
            % 如果当前值与前一个值相同，赋予相同排名
            finalRanks(sortedIndices(i)) = finalRanks(sortedIndices(i-1));
        else
            % 否则赋予新的排名
            finalRanks(sortedIndices(i)) = rank;
        end
        rank = rank + 1;  % 更新排名
    end
    % 输出均值排名和最终整数排名
    disp('均值排名:');
    disp(meanRanks);
    disp('最终整数排名:');
    disp(finalRanks);

    % 将均值排名和最终排名转换为单元格形式
    str = {'Friedamn均值排名'; '最终排名'};
    ca = num2cell([meanRanks; finalRanks]);
    str_Friedman = [str, ca];
    % 将新的行附加到原始数据上
    data_Friedman = [results_Friedamn; str_Friedman];
end
