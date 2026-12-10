clear all; close all; clc;

data_folder='/home/naxos3-raid1/labounek/data-on-porto';
project_folder=fullfile(data_folder,'baby-infant');
result_folder=fullfile(project_folder,'results');
table_folder=fullfile(project_folder,'tables');

% addpath('/home/naxos3-raid1/labounek/toolbox/matlab/spm12');
% addpath('/home/naxos3-raid1/labounek/toolbox/matlab/path_functions');

% snr_cc_ap_filename = {
%     'dmri-6shell_ap_snrdwi_ants_jhu_cc.tsv'
%     'dmri-6shell-offline_ap_snrdwi_ants_jhu_cc.tsv' 
%     'dmri-6shell-nordic_ap_snrdwi_ants_jhu_cc.tsv'
%     'dmri79_ap_snrdwi_ants_jhu_cc.tsv'
%     'dmri79-offline_ap_snrdwi_ants_jhu_cc.tsv'
%     'dmri79-nordic_ap_snrdwi_ants_jhu_cc.tsv'
%     };
% snr_cc_pa_filename = {
%     'dmri-6shell_pa_snrdwi_ants_jhu_cc.tsv'
%     'dmri-6shell-offline_pa_snrdwi_ants_jhu_cc.tsv' 
%     'dmri-6shell-nordic_pa_snrdwi_ants_jhu_cc.tsv'
%     'dmri79_pa_snrdwi_ants_jhu_cc.tsv'
%     'dmri79-offline_pa_snrdwi_ants_jhu_cc.tsv'
%     'dmri79-nordic_pa_snrdwi_ants_jhu_cc.tsv'
%     };

protocol_folder = {
        'dmri79'
        'dmri79-offline'
        'dmri79-nordic'
        };
    
protocol_name = {
        '2shell-online'
        '2shell-offline'
        '2shell-nordic'
        };

protocol_marker = {
        'cx'
        'ms'
        'kd'
        };


num_prot_to_analyze = 3;
sub = '20180915-ST001-MNBCP887679-v02-1-4mo';

rawdata_folder = cell(0,0);
data = struct([]);
v1 = struct([]);
for ind = 1:num_prot_to_analyze
    rawdata_folder{ind,1} = fullfile(result_folder,['snr-' protocol_folder{ind,1}],sub,'dtifit');
    % Read the metadata structure
    data(ind,1).info = niftiinfo(fullfile(rawdata_folder{ind,1},'data.nii.gz'));
    % Read the volumetric image using the metadata structure
    data(ind,1).v = niftiread(data(ind,1).info);
    
    v1(ind,1).info = niftiinfo(fullfile(rawdata_folder{ind,1},'dti_V1.nii.gz'));
    v1(ind,1).v = niftiread(v1(ind,1).info);
    
    if strcmp(protocol_folder{ind,1},'dmri79-nordic')
        mask.info = niftiinfo(fullfile(rawdata_folder{ind,1},'dti_manual_labels_mid_cc.nii.gz'));
        mask.v = niftiread(mask.info);
        
        bvals = load(fullfile(rawdata_folder{ind,1},'bvals'))';
        bvecs = cell2mat(table2cell(readtable(fullfile(rawdata_folder{ind,1},'bvecs'))))';
    end
end

pos_bvals1500 = bvals>1450 & bvals<1550;
pos_bvals3000 = bvals>2950 & bvals<3050;
pos_bvals0 = bvals<10;

bvecs_1500 = bvecs(pos_bvals1500,:);
bvecs_3000 = bvecs(pos_bvals3000,:);

data_roi = NaN*ones( sum(mask.v(:)) , size(data(ind,1).v, 4) , num_prot_to_analyze );
data_roi_1500 = NaN*ones( sum(mask.v(:)) , sum(pos_bvals1500) , num_prot_to_analyze );
data_roi_3000 = NaN*ones( sum(mask.v(:)) , sum(pos_bvals3000) , num_prot_to_analyze );
data_roi_0 = NaN*ones( sum(mask.v(:)) , sum(pos_bvals0) , num_prot_to_analyze );

v1_roi = NaN*ones( sum(mask.v(:)) , size(v1(ind,1).v, 4) , num_prot_to_analyze );

for ind = 1:num_prot_to_analyze  
    % 1. Reshape 'a' to collapse the first three spatial dimensions into one
    % This converts 'a' from [140 x 140 x 92 x 160] to [1803200 x 160]
    a_2d = reshape(data(ind,1).v, [], size(data(ind,1).v, 4));
    v1_2d = reshape(v1(ind,1).v, [], size(v1(ind,1).v, 4));

    % 2. Flatten the 3D mask 'b' into a 1D column vector using b(:)
    % 3. Logically index the rows of the 2D array
    data_roi(:,:,ind) = a_2d( mask.v(:)==1 , :);
    data_roi_1500(:,:,ind) = a_2d( mask.v(:)==1 , pos_bvals1500 );
    data_roi_3000(:,:,ind) = a_2d( mask.v(:)==1 , pos_bvals3000 );
    data_roi_0(:,:,ind) = a_2d( mask.v(:)==1 , pos_bvals0 );
    
    v1_roi(:,:,ind) = v1_2d( mask.v(:)==1 , :);
end

V1 = v1_roi(:,:,3);

grad_fiber_angle_1500 = NaN*ones(size(V1,1),size(bvecs_1500,1));
for x = 1:size(V1,1)
    for y = 1:size(bvecs_1500,1)
        u = V1(x,:);
        v = bvecs_1500(y,:);
        % Calculate angle in degrees
        grad_fiber_angle_1500(x,y) = atan2d(norm(cross(u,v)), dot(u,v));
        if grad_fiber_angle_1500(x,y) > 90
            grad_fiber_angle_1500(x,y) = 180 - grad_fiber_angle_1500(x,y);
        end
%         grad_fiber_angle_1500(x,y) = dot(u,v);
    end
end

grad_fiber_angle_3000 = NaN*ones(size(V1,1),size(bvecs_3000,1));
for x = 1:size(V1,1)
    for y = 1:size(bvecs_3000,1)
        u = V1(x,:);
        v = bvecs_3000(y,:);
        % Calculate angle in degrees
        grad_fiber_angle_3000(x,y) = atan2d(norm(cross(u,v)), dot(u,v));
        if grad_fiber_angle_3000(x,y) > 90
            grad_fiber_angle_3000(x,y) = 180 - grad_fiber_angle_3000(x,y);
        end
%         grad_fiber_angle_3000(x,y) = dot(u,v);
    end
end

grad_fiber_angle_1500_avg = median(grad_fiber_angle_1500);
grad_fiber_angle_3000_avg = median(grad_fiber_angle_3000);

[~, indices_grad_fiber_angle_1500_avg] = sort(grad_fiber_angle_1500_avg);
[~, indices_grad_fiber_angle_3000_avg] = sort(grad_fiber_angle_3000_avg);

sorted_data_roi_1500 = data_roi_1500(:,indices_grad_fiber_angle_1500_avg,:);
sorted_data_roi_3000 = data_roi_3000(:,indices_grad_fiber_angle_3000_avg,:);

sorted_data_roi_1500_avg = squeeze(median(sorted_data_roi_1500,1));
sorted_data_roi_3000_avg = squeeze(median(sorted_data_roi_3000,1));

h(1).fig = figure(1);
set(h(1).fig,'Position',[50 50 1000 950])
subplot(2,1,1)
for ind = 1:size(sorted_data_roi_1500_avg,2)
    plot(sorted_data_roi_1500_avg(:,ind),protocol_marker{ind,1}(1),'LineWidth',3)
    if ind == 1
        hold on
    end
end
text(6.25,0.07,'b = 1500 s/mm^2','HorizontalAlignment','left','Fontsize',16)
legend(protocol_name,'Location','SouthEast')
ylim([0 0.105])
xlim([1 size(sorted_data_roi_1500_avg,1)])
ylabel('Signal intensity (a.u.)')
grid on
hold off
set(gca,'yscale','log','FontSize',16,'LineWidth',2,'XTick',10:10:200,'XTickLabel','')

subplot(2,1,2)
for ind = 1:size(sorted_data_roi_3000_avg,2)
    plot(sorted_data_roi_3000_avg(:,ind),protocol_marker{ind,1}(1),'LineWidth',3)
    if ind == 1
        hold on
    end
end
text(6.25,0.055,'b = 3000 s/mm^2','HorizontalAlignment','left','Fontsize',16)
ylim([0 0.105])
xlim([1 size(sorted_data_roi_3000_avg,1)])
xlabel('Diffusion-weighted datapoints (sorted)')
ylabel('Signal intensity (a.u.)')
grid on
hold off
set(gca,'yscale','log','FontSize',16,'LineWidth',2,'XTick',10:10:200,'XTickLabel',10:10:200)

% a = data(ind,1).v;
% b = mask.v;

% % Read the metadata structure
% info = niftiinfo('brain.nii');
% 
% % Read the volumetric image using the metadata structure
% V = niftiread(info);