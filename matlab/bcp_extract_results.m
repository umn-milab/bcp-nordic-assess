% Useful commands:
% sub(squeeze(tract_data(strcmp(tract_data_name_dsi,'branch_volume_mm3'),2,1,:))>4000,1)
% area_end_regio = squeeze(tract_data(strcmp(tract_data_name_dsi,'total_area_of_end_regions_mm2'),strcmp(tract_tractorder,'cst'),:,:))';
clear all; clc;
close all;
data_folder='/home/naxos3-raid1/labounek/data-on-porto';
% extract_data_filename='extract_data_updated_eddy_20221013.mat';
extract_data_filename='extract_data_updated_eddy_20261103.mat';
project_folder=fullfile(data_folder,'baby-infant');
table_folder=fullfile(project_folder,'tables');
jhu_roi = 'reconstruction_specific';
save_folder = fullfile(project_folder,'pictures','bcp_paper_export_20261103');
% jhu_roi = 'same'; % Use NORDIC JHU mask for JHU-atlas based dMRI value extraction
% save_folder = fullfile(project_folder,'pictures','bcp_paper_export_same_jhu_roi');
extract_data_file = fullfile(project_folder,'results',extract_data_filename);
extract_data = 0;
if extract_data ~= 1
        load(extract_data_file)
        extract_data = 0;
end
export_images = 1;
pthr=0.05/7; % 7 paired t-tests per boxplot
tract_voxel_ratio=16; % DSI Studio --atk input parameter
fntsz=14;
lnwdth=2;
clr_grey = [1 1 1]*0.4;
voxel_edge = 1.5;% mm i.e. voxel size edge
FAx_vec = 0:0.01:1;
% Set figure sizes
fig_size_age_dependence = [50 50 1800 1280];
fig_scatterplot_size=[50 50 1600 1200];

addpath('/home/naxos3-raid1/labounek/toolbox/matlab/spm12');
addpath('/home/naxos3-raid1/labounek/toolbox/matlab/path_functions');

sub = {
        '20180401-ST001-MNBCP981664-v03-1-8mo'
        '20180408-ST001-MNBCP552990-v04-1-12mo'
        '20180419-ST001-MNBCP372377-v02-1-5mo'
        '20180423-ST001-MNBCP726893-v04-1-11mo'
        '20180502-ST001-MNBCP439083-v02-1-4mo'
        '20180504-ST001-MNBCP601017-v02-2-26mo'
        '20180509-ST001-MNBCP933910-v03-1-15mo'
        '20180510-ST001-MNBCP439999-v02-1-14mo'
        '20180515-ST001-MNBCP629130-2-2-14mo'
        '20180531-ST001-MNBCP470431-v06-1-24mo'
        '20180605-ST001-MNBCP277066-v06-1-24mo'
        '20180625-ST001-MNBCP805063-v06-2-24mo'
        '20180711-ST001-MNBCP706050-v01-1-20mo'
        '20180713-ST001-MNBCP380510-v01-1-19mo'
        '20180718-ST001-MNBCP439083-v03-1-7mo'
        '20180723-ST001-MNBCP629130-v03-1-17mo'
        '20180724-ST001-MNBCP477045-v03-1-16mo'
        '20180725-ST001-MNBCP372377-v03-1-8mo'
        '20180806-ST001-MNBCP933910-v03-1-18mo'
        '20180809-ST001-MNBCP985303-v01-1-15mo'
        '20180810-ST001-MNBCP261266-v01-1-17mo'
        '20180811-ST001-MNBCP938316-v03-1-8mo'
        '20180813-ST001-MNBCP240615-v01-1-16mo'
        '20180908-ST001-MNBCP830201-v02-1-15mo'
        '20180913-ST001-MNBCP684448-v05-2-14mo'
        '20180915-ST001-MNBCP887679-v02-1-4mo'
        '20180921-ST001-MNBCP116056-v05-1-24mo'
        '20180927-ST001-MNBCP458050-v01-1-6mo'
        '20181027-ST001-MNBCP682023-v02-1-4mo'
        '20181029-ST001-MNBCP439999-v04-2-20mo'
        '20181113-ST001-MNBCP469900-v06-1-24mo'
        '20181218-ST001-MNBCP513010-v01-1-16mo'
        };

age = [
        8
        12
        5
        11
        4
        26
        15
        14
        14
        24
        24
        24
        20
        19
        7
        17
        16
        8
        18
        15
        17
        8
        16
        15
        14
        4
        24
        6
        4
        20
        24
        16
];

protocol_folder = {
        'dmri79'
        'dmri79-offline'
        'dmri79-nordic'
        'dmri-6shell'
        'dmri-6shell-offline'
        'dmri-6shell-nordic'
        };

protocol_name = {
        '2shell-online'
        '2shell-offline'
        '2shell-nordic'
        '6shell-online'
        '6shell-offline'
        '6shell-nordic'
        };

protocol_marker = {
        'cx'
        'ms'
        'kd'
        'go'
        'yv'
        'r^'
        };

protocol_order = [1 2 4 5 3 6];

tsnr_filename = {
    'dmri-6shell_tsnrdwibrain.tsv'
    'dmri-6shell-offline_tsnrdwibrain.tsv' 
    'dmri-6shell-nordic_tsnrdwibrain.tsv'
    'dmri79_tsnrdwibrain.tsv'
    'dmri79-offline_tsnrdwibrain.tsv'
    'dmri79-nordic_tsnrdwibrain.tsv'
    };
tsnr_label = {
    '6shell-online';
    '6shell-offline';
    '6shell-nordic';
    '2shell-online';
    '2shell-offline';
    '2shell-nordic';
    };
tsnr_metric = 'tSNR';

fwhm_filename = {
    'dmri-6shell_fwhm.tsv'
    'dmri-6shell-offline_fwhm.tsv'
    'dmri-6shell-nordic_fwhm.tsv' 
    'dmri79_fwhm.tsv'
    'dmri79-offline_fwhm.tsv'
    'dmri79-nordic_fwhm.tsv' 
    };
fwhm_label=tsnr_label;
fwhm_metric = 'FWHM [mm]';

snr_metric = 'Inverse noise variance';
snr_label=tsnr_label;
snr_slf_ap_filename = {
    'dmri-6shell_ap_snrdwi_ants_jhu_slf.tsv'
    'dmri-6shell-offline_ap_snrdwi_ants_jhu_slf.tsv' 
    'dmri-6shell-nordic_ap_snrdwi_ants_jhu_slf.tsv'
    'dmri79_ap_snrdwi_ants_jhu_slf.tsv'
    'dmri79-offline_ap_snrdwi_ants_jhu_slf.tsv'
    'dmri79-nordic_ap_snrdwi_ants_jhu_slf.tsv'
    };
snr_slf_pa_filename = {
    'dmri-6shell_pa_snrdwi_ants_jhu_slf.tsv'
    'dmri-6shell-offline_pa_snrdwi_ants_jhu_slf.tsv' 
    'dmri-6shell-nordic_pa_snrdwi_ants_jhu_slf.tsv'
    'dmri79_pa_snrdwi_ants_jhu_slf.tsv'
    'dmri79-offline_pa_snrdwi_ants_jhu_slf.tsv'
    'dmri79-nordic_pa_snrdwi_ants_jhu_slf.tsv'
    };
snr_cst_ap_filename = {
    'dmri-6shell_ap_snrdwi_ants_jhu_cst.tsv'
    'dmri-6shell-offline_ap_snrdwi_ants_jhu_cst.tsv' 
    'dmri-6shell-nordic_ap_snrdwi_ants_jhu_cst.tsv'
    'dmri79_ap_snrdwi_ants_jhu_cst.tsv'
    'dmri79-offline_ap_snrdwi_ants_jhu_cst.tsv'
    'dmri79-nordic_ap_snrdwi_ants_jhu_cst.tsv'
    };
snr_cst_pa_filename = {
    'dmri-6shell_pa_snrdwi_ants_jhu_cst.tsv'
    'dmri-6shell-offline_pa_snrdwi_ants_jhu_cst.tsv' 
    'dmri-6shell-nordic_pa_snrdwi_ants_jhu_cst.tsv'
    'dmri79_pa_snrdwi_ants_jhu_cst.tsv'
    'dmri79-offline_pa_snrdwi_ants_jhu_cst.tsv'
    'dmri79-nordic_pa_snrdwi_ants_jhu_cst.tsv'
    };
snr_cc_ap_filename = {
    'dmri-6shell_ap_snrdwi_ants_jhu_cc.tsv'
    'dmri-6shell-offline_ap_snrdwi_ants_jhu_cc.tsv' 
    'dmri-6shell-nordic_ap_snrdwi_ants_jhu_cc.tsv'
    'dmri79_ap_snrdwi_ants_jhu_cc.tsv'
    'dmri79-offline_ap_snrdwi_ants_jhu_cc.tsv'
    'dmri79-nordic_ap_snrdwi_ants_jhu_cc.tsv'
    };
snr_cc_pa_filename = {
    'dmri-6shell_pa_snrdwi_ants_jhu_cc.tsv'
    'dmri-6shell-offline_pa_snrdwi_ants_jhu_cc.tsv' 
    'dmri-6shell-nordic_pa_snrdwi_ants_jhu_cc.tsv'
    'dmri79_pa_snrdwi_ants_jhu_cc.tsv'
    'dmri79-offline_pa_snrdwi_ants_jhu_cc.tsv'
    'dmri79-nordic_pa_snrdwi_ants_jhu_cc.tsv'
    };

tract_list = {
        'Corticospinal_Tract_L'
        'Corticospinal_Tract_R'
        'Superior_Longitudinal_Fasciculus1_L'
        'Superior_Longitudinal_Fasciculus1_R'
        'Superior_Longitudinal_Fasciculus2_L'
        'Superior_Longitudinal_Fasciculus2_R'
        'Superior_Longitudinal_Fasciculus3_L'
        'Superior_Longitudinal_Fasciculus3_R'
        'Corpus_Callosum_Body'
        'Corpus_Callosum_Forceps_Major'
        'Corpus_Callosum_Forceps_Minor'
        };
tract_keywords = {
        'Superior_Longitudinal_Fasciculus'
        'Corticospinal_Tract'
        'Corpus_Callosum'
        };
tract_tractorder = {'slf','cst','cc'};

%% Data extraction
if extract_data == 1
    g = fittype('a-b*exp(-c*x)');
    fitorder=3;
    age_min = 3;
    age_max = 27;
    age_lin = age_min:0.2:age_max;
    clr = {'c' 'k' 'g' 'r'};
    trct_num=3;
    metr_num=6;
    whichdti='single-shell-1500';

    age_stat = [mean(age) std(age)];

    slf_mean_f1 = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_mean_f2 = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_mean_f3 = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_prctl_f2 = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_prctl_f3 = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_dispersion2 = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_dispersion3 = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_mean_fa = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_mean_md = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_mean_fsum = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_mean_ad = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_mean_rd = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_mean_d = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_mean_kappa = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_mean_ndi = NaN*ones(size(sub,1),size(protocol_folder,1));
    slf_mean_odi = NaN*ones(size(sub,1),size(protocol_folder,1));

    cst_prctl_fa = NaN*ones(size(sub,1),size(protocol_folder,1));
    cst_prctl_md = NaN*ones(size(sub,1),size(protocol_folder,1));
    cst_prctl_fsum = NaN*ones(size(sub,1),size(protocol_folder,1));
    cst_prctl_ad = NaN*ones(size(sub,1),size(protocol_folder,1));
    cst_prctl_rd = NaN*ones(size(sub,1),size(protocol_folder,1));
    cst_prctl_d = NaN*ones(size(sub,1),size(protocol_folder,1));
    cst_prctl_kappa = NaN*ones(size(sub,1),size(protocol_folder,1));
    cst_prctl_ndi = NaN*ones(size(sub,1),size(protocol_folder,1));
    cst_prctl_odi = NaN*ones(size(sub,1),size(protocol_folder,1));

    cc_prctl_fa = NaN*ones(size(sub,1),size(protocol_folder,1));
    cc_prctl_md = NaN*ones(size(sub,1),size(protocol_folder,1));
    cc_prctl_fsum = NaN*ones(size(sub,1),size(protocol_folder,1));
    cc_prctl_ad = NaN*ones(size(sub,1),size(protocol_folder,1));
    cc_prctl_rd = NaN*ones(size(sub,1),size(protocol_folder,1));
    cc_prctl_d = NaN*ones(size(sub,1),size(protocol_folder,1));
    cc_prctl_kappa = NaN*ones(size(sub,1),size(protocol_folder,1));
    cc_prctl_ndi = NaN*ones(size(sub,1),size(protocol_folder,1));
    cc_prctl_odi = NaN*ones(size(sub,1),size(protocol_folder,1));
    
   brain_fa_kernel = NaN*ones(size(FAx_vec,2),size(sub,1),size(protocol_folder,1));

    mv_mean = NaN*ones(size(sub,1),size(protocol_folder,1));

    for sb = 1:size(sub,1)
        for pr = 1:size(protocol_folder,1)
            sub_folder= fullfile(project_folder,'results',protocol_folder{pr,1},sub{sb,1});
            if contains(protocol_folder{pr,1},'dmri79') && strcmp(jhu_roi,'same')
                    jhu_folder = fullfile(project_folder,'results','dmri79-nordic',sub{sb,1});
            elseif contains(protocol_folder{pr,1},'6shell') && strcmp(jhu_roi,'same')
                    jhu_folder = fullfile(project_folder,'results','dmri-6shell-nordic',sub{sb,1});
            else
                    jhu_folder = sub_folder;
            end
            if strcmp(whichdti,'single-shell-1500')
                FA_file = fullfile(sub_folder,'single-shell-1500','dti_FA');
                MD_file = fullfile(sub_folder,'single-shell-1500','dti_MD');
                AD_file = fullfile(sub_folder,'single-shell-1500','dti_AD');
                RD_file = fullfile(sub_folder,'single-shell-1500','dti_RD');
            else
                FA_file = fullfile(sub_folder,'dti_FA');
                MD_file = fullfile(sub_folder,'dti_MD');
                AD_file = fullfile(sub_folder,'dti_AD');
                RD_file = fullfile(sub_folder,'dti_RD');
            end
            JHU_file = fullfile(jhu_folder,'ants_jhu_labels');
            f1_file = fullfile([sub_folder '.bedpostX'],'mean_f1samples');
            f2_file = fullfile([sub_folder '.bedpostX'],'mean_f2samples');
            f3_file = fullfile([sub_folder '.bedpostX'],'mean_f3samples');
            dispersion2_file = fullfile([sub_folder '.bedpostX'],'dyads2_dispersion');
            dispersion3_file = fullfile([sub_folder '.bedpostX'],'dyads2_dispersion');
            fsum_file = fullfile([sub_folder '.bedpostX'],'mean_fsumsamples');
            d_file = fullfile([sub_folder '.bedpostX'],'mean_dsamples');
            kappa_file = fullfile(sub_folder,'NODDI','matlab-toolbox','FIT_kappa');
            ndi_file = fullfile(sub_folder,'NODDI','matlab-toolbox','FIT_ficvf');
            odi_file = fullfile(sub_folder,'NODDI','matlab-toolbox','FIT_odi');
            eddy_file = fullfile(sub_folder,'eddy.eddy_parameters');

            if isfile([f2_file '.nii.gz']) && isfile([JHU_file '.nii.gz']) && isfile([FA_file '.nii.gz']) && isfile([fsum_file '.nii.gz']) && isfile([odi_file '.nii.gz']) ...
                    && ~(strcmp(sub{sb,1},'20180531-ST001-MNBCP470431-v06-1-24mo') && contains(protocol_folder{pr,1},'6shell')) ...
                    && ~strcmp(sub{sb,1},'20181029-ST001-MNBCP439999-v04-2-20mo')
%                     && ~(strcmp(sub{sb,1},'20181218-ST001-MNBCP513010-v01-1-16mo') && strcmp(protocol_folder{pr,1},'dmri79-offline')) ...
%                     && ~(strcmp(sub{sb,1},'20181218-ST001-MNBCP513010-v01-1-16mo') && strcmp(protocol_folder{pr,1},'dmri79-nordic'))
%                     && ~(strcmp(sub{sb,1},'20180419-ST001-MNBCP372377-v02-1-5mo') && strcmp(protocol_folder{pr,1},'dmri-6shell-offline')) ...
%                     && ~(strcmp(sub{sb,1},'20180605-ST001-MNBCP277066-v06-1-24mo') && strcmp(protocol_folder{pr,1},'dmri-6shell-offline'))
                    %&& ~(strcmp(sub{sb,1},'20180718-ST001-MNBCP439083-v03-1-7mo') && strcmp(protocol_folder{pr,1},'dmri-6shell-nordic')) ...
                    %&& ~(strcmp(sub{sb,1},'20181027-ST001-MNBCP682023-v02-1-4mo') && strcmp(protocol_folder{pr,1},'dmri79-nordic'))
                eddy_param=load(eddy_file);
                eddy_param = sqrt(eddy_param(:,1).^2 + eddy_param(:,2).^2 + eddy_param(:,3).^2);
                mv_mean(sb,pr) = mean(eddy_param(:));

                FA = importnifti(FA_file,1);
                MD = 10^3*importnifti(MD_file,1);
                AD = 10^3*importnifti(AD_file,1);
                RD = 10^3*importnifti(RD_file,1);
                fsum = importnifti(fsum_file,1);
                d = 10^3*importnifti(d_file,1);
                jhu = importnifti(JHU_file,1);
                f1 = importnifti(f1_file,1);
                f2 = importnifti(f2_file,1);
                f3 = importnifti(f3_file,1);
                dispersion2 = importnifti(dispersion2_file,1);
                dispersion3 = importnifti(dispersion3_file,1);
                kappa = importnifti(kappa_file,1);
                ndi = importnifti(ndi_file,1);
                odi = importnifti(odi_file,1);

                slf_roi = jhu==41 | jhu==42;
                slf_f1 = f1(slf_roi);
                slf_f2 = f2(f2>0.05 & slf_roi);
                slf_f3 = f3(f3>0.05 & slf_roi);
                slf_jhu = jhu(slf_roi);
                slf_dispersion2(sb,pr) = mean(dispersion2(f2>0.05 & slf_roi));
                slf_dispersion3(sb,pr) = mean(dispersion3(f3>0.05 & slf_roi));
                slf_fsum = fsum(slf_roi);
                slf_d = d(slf_roi);
                slf_kappa = kappa(slf_roi);
                slf_ndi = ndi(slf_roi);
                slf_odi = odi(slf_roi);
                slf_kappa(slf_fsum<0.1 | slf_fsum>0.99) = [];
                slf_ndi(slf_fsum<0.1 | slf_fsum>0.99) = [];
                slf_odi(slf_fsum<0.1 | slf_fsum>0.99) = [];
                slf_d(slf_fsum<0.1 | slf_fsum>0.99) = [];
                slf_fsum(slf_fsum<0.1 | slf_fsum>0.99) = [];
                slf_fa = FA(slf_roi);
                slf_md = MD(slf_roi);
                slf_ad = AD(slf_roi);
                slf_rd = RD(slf_roi);
                slf_md(slf_fa<0.1 | slf_fa>0.99) = [];
                slf_ad(slf_fa<0.1 | slf_fa>0.99) = [];
                slf_rd(slf_fa<0.1 | slf_fa>0.99) = [];
                slf_fa(slf_fa<0.1 | slf_fa>0.99) = [];

                slf_prctl_f2(sb,pr) = 100*size(slf_f2,1)/size(slf_jhu,1);
                slf_prctl_f3(sb,pr) = 100*size(slf_f3,1)/size(slf_jhu,1);
                slf_mean_f1(sb,pr) = mean(slf_f1,1);
                slf_mean_f2(sb,pr) = mean(slf_f2,1);
                slf_mean_f3(sb,pr) = mean(slf_f3,1);
                slf_mean_md(sb,pr) = mean(slf_md);
                slf_mean_ad(sb,pr) = mean(slf_ad);
                slf_mean_rd(sb,pr) = mean(slf_rd);
                slf_mean_fa(sb,pr) = mean(slf_fa);
                slf_mean_fsum(sb,pr) = mean(slf_fsum);
                slf_mean_d(sb,pr) = mean(slf_d);
                slf_mean_kappa(sb,pr) = mean(slf_kappa);
                slf_mean_ndi(sb,pr) = mean(slf_ndi);
                slf_mean_odi(sb,pr) = mean(slf_odi);

                cst_roi=jhu==7 | jhu==8 | jhu==15 | jhu==16 | jhu==19 | jhu==20; %| jhu==25 | jhu==26
                cst_fsum = fsum(cst_roi);
                cst_d = d(cst_roi);
                cst_kappa = kappa(cst_roi);
                cst_ndi = ndi(cst_roi);
                cst_odi = odi(cst_roi);
                cst_kappa(cst_fsum<0.1 | cst_fsum>0.99) = [];
                cst_ndi(cst_fsum<0.1 | cst_fsum>0.99) = [];
                cst_odi(cst_fsum<0.1 | cst_fsum>0.99) = [];
                cst_d(cst_fsum<0.1 | cst_fsum>0.99) = [];
                cst_fsum(cst_fsum<0.1 | cst_fsum>0.99) = [];
                cst_fa = FA(cst_roi);
                cst_md = MD(cst_roi);
                cst_ad = AD(cst_roi);
                cst_rd = RD(cst_roi);
                cst_md(cst_fa<0.1 | cst_fa>0.99) = [];
                cst_ad(cst_fa<0.1 | cst_fa>0.99) = [];
                cst_rd(cst_fa<0.1 | cst_fa>0.99) = [];
                cst_fa(cst_fa<0.1 | cst_fa>0.99) = [];

                cst_prctl_md(sb,pr) = mean(cst_md);
                cst_prctl_ad(sb,pr) = mean(cst_ad);
                cst_prctl_rd(sb,pr) = mean(cst_rd);
                cst_prctl_fa(sb,pr) = mean(cst_fa);
                cst_prctl_fsum(sb,pr) = mean(cst_fsum);
                cst_prctl_d(sb,pr) = mean(cst_d);
                cst_prctl_kappa(sb,pr) = mean(cst_kappa);
                cst_prctl_ndi(sb,pr) = mean(cst_ndi);
                cst_prctl_odi(sb,pr) = mean(cst_odi);

                cc_roi = jhu==3 | jhu==4 | jhu==5;
                cc_fsum = fsum(cc_roi);
                cc_d = d(cc_roi);
                cc_kappa = kappa(cc_roi);
                cc_ndi = ndi(cc_roi);
                cc_odi = odi(cc_roi);
                cc_kappa(cc_fsum<0.1 | cc_fsum>0.99) = [];
                cc_ndi(cc_fsum<0.1 | cc_fsum>0.99) = [];
                cc_odi(cc_fsum<0.1 | cc_fsum>0.99) = [];
                cc_d(cc_fsum<0.1 | cc_fsum>0.99) = [];
                cc_fsum(cc_fsum<0.1 | cc_fsum>0.99) = [];
                cc_fa = FA(cc_roi);
                cc_md = MD(cc_roi);
                cc_ad = AD(cc_roi);
                cc_rd = RD(cc_roi);
                cc_md(cc_fa<0.1 | cc_fa>0.99) = [];
                cc_ad(cc_fa<0.1 | cc_fa>0.99) = [];
                cc_rd(cc_fa<0.1 | cc_fa>0.99) = [];
                cc_fa(cc_fa<0.1 | cc_fa>0.99) = [];

                cc_prctl_md(sb,pr) = mean(cc_md);
                cc_prctl_ad(sb,pr) = mean(cc_ad);
                cc_prctl_rd(sb,pr) = mean(cc_rd);
                cc_prctl_fa(sb,pr) = mean(cc_fa);
                cc_prctl_fsum(sb,pr) = mean(cc_fsum);
                cc_prctl_d(sb,pr) = mean(cc_d);
                cc_prctl_kappa(sb,pr) = mean(cc_kappa);
                cc_prctl_ndi(sb,pr) = mean(cc_ndi);
                cc_prctl_odi(sb,pr) = mean(cc_odi);
                
                brain_fa = FA(FA>0.01 & FA<0.99);
                pd = fitdist(brain_fa,'Kernel');
                y_pdf = pdf(pd,FAx_vec);
                brain_fa_kernel(:,sb,pr) = y_pdf/sum(y_pdf);
            end
        end
        disp([sub{sb} ' processed.'])
    end

    [rtmp, ptmp] = corrcoef([age slf_prctl_f2],'Rows','Pairwise');
    r_cross = rtmp(1,2:end);
    r_cross(2,:) = ptmp(1,2:end);
    [rtmp, ptmp] = corrcoef([age slf_prctl_f3],'Rows','Pairwise');
    r_cross(3,:) = rtmp(1,2:end);
    r_cross(4,:) = ptmp(1,2:end);
    for pr = 1:size(protocol_folder,1)
        [rtmp, ptmp] = corrcoef([mv_mean(:,pr) slf_prctl_f2(:,pr)],'Rows','Pairwise');
        r_cross(5,pr) = rtmp(1,2);
        r_cross(6,pr) = ptmp(1,2);
        [rtmp, ptmp] = corrcoef([mv_mean(:,pr) slf_prctl_f3(:,pr)],'Rows','Pairwise');
        r_cross(7,pr) = rtmp(1,2);
        r_cross(8,pr) = ptmp(1,2);
    end
    [rtmp, ptmp] = corrcoef([age mv_mean],'Rows','Pairwise');
    r_cross(9,:) = rtmp(1,2:end);
    r_cross(10,:) = ptmp(1,2:end);

    parfit = cell(0,0);
    parfitS = cell(0,0);
    parfitmu = cell(0,0);
    crossfit = cell(0,0);
    crossfitS = cell(0,0);
    crossfitmu = cell(0,0);
    crossinvexpfit = cell(0,0);
    r_tract=zeros(metr_num,trct_num,size(protocol_folder,1));
    p_tract=zeros(metr_num,trct_num,size(protocol_folder,1));
    nmi_tract=zeros(metr_num,trct_num,size(protocol_folder,1));

    yfit=zeros(metr_num,trct_num,size(protocol_folder,1),size(age_lin,2));
    yfit_delta = zeros(metr_num,trct_num,size(protocol_folder,1),size(age_lin,2));
    yfit_err = zeros(metr_num,trct_num,size(protocol_folder,1));
    ycrossfit=zeros(2,size(protocol_folder,1),size(age_lin,2));
    ycrossfit_delta = zeros(2,size(protocol_folder,1),size(age_lin,2));
    ycrossinvexpfit=zeros(2,size(protocol_folder,1),size(age_lin,2));
    
    data = zeros(metr_num,trct_num,size(protocol_folder,1),size(sub,1));
    data(1,1,:,:) = slf_mean_md';
    data(1,2,:,:) = cst_prctl_md';
    data(1,3,:,:) = cc_prctl_md';
    data(2,1,:,:) = slf_mean_fa';
    data(2,2,:,:) = cst_prctl_fa';
    data(2,3,:,:) = cc_prctl_fa';
    data(3,1,:,:) = slf_mean_fsum';
    data(3,2,:,:) = cst_prctl_fsum';
    data(3,3,:,:) = cc_prctl_fsum';
    data(4,1,:,:) = slf_mean_ad';
    data(4,2,:,:) = cst_prctl_ad';
    data(4,3,:,:) = cc_prctl_ad';
    data(5,1,:,:) = slf_mean_rd';
    data(5,2,:,:) = cst_prctl_rd';
    data(5,3,:,:) = cc_prctl_rd';
    data(6,1,:,:) = slf_mean_d';
    data(6,2,:,:) = cst_prctl_d';
    data(6,3,:,:) = cc_prctl_d';
    data(7,1,:,:) = slf_mean_kappa';
    data(7,2,:,:) = cst_prctl_kappa';
    data(7,3,:,:) = cc_prctl_kappa';
    data(8,1,:,:) = slf_mean_ndi';
    data(8,2,:,:) = cst_prctl_ndi';
    data(8,3,:,:) = cc_prctl_ndi';
    data(9,1,:,:) = slf_mean_odi';
    data(9,2,:,:) = cst_prctl_odi';
    data(9,3,:,:) = cc_prctl_odi';
    data_name = {'MD', 'FA','fsum','AD','RD','d','kappa','ndi','odi'};
    data_tractorder={'slf','cst','cc'};
    
    for pr = 1:size(protocol_folder,1)     
        [crossfit{1,1,pr}, crossfitS{1,1,pr},crossfitmu{1,1,pr}] = polyfit(age(~isnan(slf_prctl_f2(:,pr))),slf_prctl_f2(~isnan(slf_prctl_f2(:,pr)),pr),fitorder);
        [crossfit{2,1,pr}, crossfitS{2,1,pr},crossfitmu{2,1,pr}] = polyfit(age(~isnan(slf_prctl_f3(:,pr))),slf_prctl_f3(~isnan(slf_prctl_f3(:,pr)),pr),fitorder);       
        x = age(~isnan(slf_prctl_f2(:,pr)));
        y = slf_prctl_f2(~isnan(slf_prctl_f2(:,pr)),pr);
        crossinvexpfit{1,1,pr} = fit(x,y,g,'StartPoint',[[ones(size(x)), -exp(-x)]\y; 1]);
        y = slf_prctl_f3(~isnan(slf_prctl_f3(:,pr)),pr);
        crossinvexpfit{2,1,pr} = fit(x,y,g,'StartPoint',[[ones(size(x)), -exp(-x)]\y; 1]);
                
        for metr = 1:size(data,1)  
            for trct = 1:size(data,2)
                data_vec = squeeze(data(metr,trct,pr,:));
                [rtmp, ptmp] = corrcoef([age data_vec],'Rows','Pairwise');
                r_tract(metr,trct,pr) = rtmp(1,2);
                p_tract(metr,trct,pr) = ptmp(1,2);
                
                nmi_tract(metr,trct,pr) = nmi_eval(age,data_vec);
                
                [parfit{metr,trct,pr}, parfitS{metr,trct,pr}, parfitmu{metr,trct,pr}] = polyfit(age(~isnan(data_vec)),data_vec(~isnan(data_vec)),fitorder);
                 
                [yfit(metr,trct,pr,:), yfit_delta(metr,trct,pr,:) ]= polyval(parfit{metr,trct,pr},age_lin,parfitS{metr,trct,pr},parfitmu{metr,trct,pr});
%                 [yfit(metr,trct,pr,:), yfit_delta(metr,trct,pr,:) ]= polyval(parfit{metr,trct,pr},age_lin,parfitS{metr,trct,pr});
                yfit_err(metr,trct,pr) = mean(yfit_delta(metr,trct,pr,:));
            end
            if metr <= 2
                [ycrossfit(metr,pr,:), ycrossfit_delta(metr,pr,:) ]= polyval(crossfit{metr,1,pr},age_lin,crossfitS{metr,1,pr},parfitmu{metr,1,pr});
                ycrossinvexpfit(metr,pr,:) = crossinvexpfit{metr,1,pr}(age_lin);
            end
        end
    end
    save(extract_data_file)
end
%% Extract SNR and FWHM
fwhm = build_measurements(table_folder,fwhm_filename,fwhm_label,fwhm_metric);
tsnr = build_measurements(table_folder,tsnr_filename,tsnr_label,tsnr_metric);

snr_slf = build_measurements(table_folder,snr_slf_ap_filename,snr_label,snr_metric);
snr_slf_pa = build_measurements(table_folder,snr_slf_pa_filename,snr_label,snr_metric);
snr_slf.data =  (snr_slf.data + snr_slf_pa.data) / 2;
snr_slf.relchange =  (snr_slf.relchange + snr_slf_pa.relchange) / 2;
snr_slf.metric = [snr_slf.metric ' (SLF)'];

snr_cst = build_measurements(table_folder,snr_cst_ap_filename,snr_label,snr_metric);
snr_cst_pa = build_measurements(table_folder,snr_cst_pa_filename,snr_label,snr_metric);
snr_cst.data =  (snr_cst.data + snr_cst_pa.data) / 2;
snr_cst.relchange =  (snr_cst.relchange + snr_cst_pa.relchange) / 2;
snr_cst.metric = [snr_cst.metric ' (CST)'];

snr_cc = build_measurements(table_folder,snr_cc_ap_filename,snr_label,snr_metric);
snr_cc_pa = build_measurements(table_folder,snr_cc_pa_filename,snr_label,snr_metric);
snr_cc.data =  (snr_cc.data + snr_cc_pa.data) / 2;
snr_cc.relchange =  (snr_cc.relchange + snr_cc_pa.relchange) / 2;
snr_cc.metric = [snr_cc.metric ' (CC)'];

bmin = min(fwhm.bvals);
bmax = max(fwhm.bvals);
%% Extract tractography measurements
for trid = 1:size(tract_list,1)
        tract(trid,1) = build_tractography_measurements(table_folder,protocol_folder,tract_list{trid,1},protocol_name,tract_voxel_ratio);
end
for trid = 1:size(tract_keywords,1)
        [tractometry(trid,1), tract_data(:,trid,:,:), tract_data_name] = merge_tractography_measurements(tract,tract_keywords{trid,1});
end
tract_data_name_dsi = tract_data_name;
tract_data_name = correct_tract_data_name(tract_data_name);
% Exclude outlier in 2shell-online CSt tractography measurement (Streamlines for both sides appers fine but branch volume measure is 9400 for left side, i.e. some fail in DSI Studio value estimate)
out_pos = squeeze(tract_data(strcmp(tract_data_name_dsi,'branch_volume_mm3'),strcmp(tract_tractorder,'cst'),strcmp(protocol_name,'2shell-online'),:))>10000;
tract_data(strcmp(tract_data_name_dsi,'branch_volume_mm3'),strcmp(tract_tractorder,'cst'),strcmp(protocol_name,'2shell-online'),out_pos) = NaN;
%% yfit on tract_data
for pr = 1:size(protocol_folder,1)
        for metr = 1:size(tract_data,1)  
                for trct = 1:size(tract_data,2)
                        data_vec = squeeze(tract_data(metr,trct,pr,:));
                        [rtmp, ptmp] = corrcoef([age data_vec],'Rows','Pairwise');
                        tract_r_tract(metr,trct,pr) = rtmp(1,2);
                        tract_p_tract(metr,trct,pr) = ptmp(1,2);

                        [tract_parfit{metr,trct,pr}, tract_parfitS{metr,trct,pr}, tract_parfitmu{metr,trct,pr}] = polyfit(age(~isnan(data_vec)),data_vec(~isnan(data_vec)),fitorder);

                        [tract_yfit(metr,trct,pr,:), tract_yfit_delta(metr,trct,pr,:) ]= polyval(tract_parfit{metr,trct,pr},age_lin,tract_parfitS{metr,trct,pr},tract_parfitmu{metr,trct,pr});
                        tract_yfit_err(metr,trct,pr) = mean(tract_yfit_delta(metr,trct,pr,:));
                end
        end
end
%% Results talbe of microstructural measurements derived by JHU atlas
dmri_id = [find(strcmp(data_name,'FA')==1)
        find(strcmp(data_name,'MD')==1)
        find(strcmp(data_name,'RD')==1)
        find(strcmp(data_name,'AD')==1)
        find(strcmp(data_name,'fsum')==1)
        find(strcmp(data_name,'d')==1)
        find(strcmp(data_name,'kappa')==1)
        find(strcmp(data_name,'ndi')==1)
        find(strcmp(data_name,'odi')==1)]'; % FA, MD, RD, AD, fsum, d , kappa, NDI and ODI indexes in data variable
[tbl_dmri_jhu, tbl_dmri_jhu_p, tbl_dmri_jhu_reduced, r_mov_jhu, p_mov_jhu] = build_table(data,dmri_id,protocol_name,age,mv_mean,{'FA' 'MD' 'RD' 'AD' 'fsum' 'd' 'kappa' 'NDI' 'ODI'});
reproducibility_dmri_jhu = assess_reproducibility(data,dmri_id,protocol_name,{'FA' 'MD' 'RD' 'AD' 'fsum' 'd' 'kappa' 'NDI' 'ODI'});
%% Results talbe of microstructural measurements derived by tractography
tractdmri_pos = [
        find(strcmp(tract_data_name_dsi,'FA')==1)
        find(strcmp(tract_data_name_dsi,'MD')==1)
        find(strcmp(tract_data_name_dsi,'RD')==1)
        find(strcmp(tract_data_name_dsi,'AD')==1)
        find(strcmp(tract_data_name_dsi,'fsum')==1)
        find(strcmp(tract_data_name_dsi,'d')==1)
        find(strcmp(tract_data_name_dsi,'kappa')==1)
        find(strcmp(tract_data_name_dsi,'ficvf')==1)
        find(strcmp(tract_data_name_dsi,'odi')==1)
        ]';
tractdmri_id = 1:size(tractdmri_pos,2); % FA, MD, RD, AD, fsum, d , kappa, NDI and ODI indexes in data variable [21 24 25 23 22 26 27 28 30]
[tbl_dmri_tract, tbl_dmri_tract_p, tbl_dmri_tract_reduced, r_mov_tract, p_mov_tract] = build_table(tract_data(tractdmri_pos,:,:,:),tractdmri_id,protocol_name,age,mv_mean,{'FA' 'MD' 'RD' 'AD' 'fsum' 'd' 'kappa' 'NDI' 'ODI'});
reproducibility_dmri_tract = assess_reproducibility(tract_data(tractdmri_pos,:,:,:),tractdmri_id,protocol_name,{'FA' 'MD' 'RD' 'AD' 'fsum' 'd' 'kappa' 'NDI' 'ODI'});
%% Definhe tractometry variables and positions
tractometry_list = {'mean_length_mm' 'volume_mm3' 'number_of_tracts' 'span_mm' 'curl' 'elongation' ...
        'diameter_mm' 'trunk_volume_mm3' 'branch_volume_mm3' 'total_radius_of_end_regions_mm' 'total_surface_area_mm2' 'total_area_of_end_regions_mm2'};
tractometry_pos = zeros(1,size(tractometry_list,2));
tractometry_ylbl = {'n/a'};
tractometry_ylbl = repmat(tractometry_ylbl,size(tractometry_pos,2),size(tract_data,2));
for ind = 1:size(tractometry_list,2)
        tractometry_pos(1,ind) = find(strcmp(tract_data_name_dsi,tractometry_list{1,ind})==1);
        tractometry_ylbl{ind,1} = tract_data_name{1,tractometry_pos(1,ind)};
end
tractometry_ylbl_pos = 1:size(tractometry_list,2);
%% Results talbe of tractometry
tractometry_id = 1:size(tractometry_pos,2);
[tbl_tractometry, tbl_tractometry_p, tbl_tractometry_reduced, r_mov_tractometry, p_mov_tractometry] = build_table(tract_data(tractometry_pos,:,:,:),tractometry_id,protocol_name,age,mv_mean,tract_data_name(1,tractometry_pos));
reproducibility_tractometry = assess_reproducibility(tract_data(tractometry_pos,:,:,:),tractometry_id,protocol_name,tract_data_name(1,tractometry_pos));
%% Test differences between JHU-atlas and tractography based results
cov_jhu = cell2mat(tbl_dmri_jhu_reduced([3:8 11:16 19:24],4:3:end));
cov_tract = cell2mat(tbl_dmri_tract_reduced([3:8 11:16 19:24],4:3:end));
cov_tractometry = cell2mat(tbl_tractometry_reduced([3:8 11:16 19:24],4:3:end));
corr_jhu = cell2mat(tbl_dmri_jhu_reduced([3:8 11:16 19:24],2:3:end-2));
corr_tract = cell2mat(tbl_dmri_tract_reduced([3:8 11:16 19:24],2:3:end-2));
corr_tractometry = cell2mat(tbl_tractometry_reduced([3:8 11:16 19:24],2:3:end-2));
[cov_stat, corr_stat] = compare_atlas_with_tractography(cov_jhu,cov_tract,corr_jhu,corr_tract,r_mov_jhu,r_mov_tract);
tractometry_stat = tractometry_stats(cov_tractometry,corr_tractometry,r_mov_tractometry);
%% Identify candidate for a biomarker of early developing brain
% tbl_dmri_jhu_reduced{2,1}='';tbl_dmri_jhu_reduced{10,1}='';tbl_dmri_jhu_reduced{18,1}='';
% biomarker_d_jhu_corr_age = cell2mat(tbl_dmri_jhu_reduced(contains(tbl_dmri_jhu_reduced(:,1),'-nordic'),strcmp(tbl_dmri_jhu_reduced(1,:),'d')));
% biomarker_d_jhu_corr_age = [ mean(biomarker_d_jhu_corr_age) std(biomarker_d_jhu_corr_age) ];

[biomarker.d_jhu_corr_age, biomarker.d_jhu_cov] = identify_biomarker(tbl_dmri_jhu_reduced,'d');
[biomarker.d_tract_corr_age, biomarker.d_tract_cov] = identify_biomarker(tbl_dmri_tract_reduced,'d');
[biomarker.odi_jhu_corr_age, biomarker.odi_jhu_cov] = identify_biomarker(tbl_dmri_jhu_reduced,'ODI');
[biomarker.odi_tract_corr_age, biomarker.odi_tract_cov] = identify_biomarker(tbl_dmri_tract_reduced,'ODI');
[biomarker.elongation_tractometry_corr_age, biomarker.elongation_tractometry_cov] = identify_biomarker(tbl_tractometry_reduced,'Elongation');
[biomarker.diameter_tractometry_corr_age, biomarker.diameter_tractometry_cov] = identify_biomarker(tbl_tractometry_reduced,'Diameter [mm]');
[biomarker.trunkvolume_tractometry_corr_age, biomarker.trunkvolume_tractometry_cov] = identify_biomarker(tbl_tractometry_reduced,'Trunk volume [mm^3]');
[biomarker.branchvolume_tractometry_corr_age, biomarker.branchvolume_tractometry_cov] = identify_biomarker(tbl_tractometry_reduced,'Branch volume [mm^3]');

biomarker.tbl = [
        biomarker.d_jhu_cov biomarker.d_jhu_corr_age;
        biomarker.d_tract_cov biomarker.d_tract_corr_age;
        biomarker.odi_jhu_cov biomarker.odi_jhu_corr_age;
        biomarker.odi_tract_cov biomarker.odi_tract_corr_age;
        biomarker.elongation_tractometry_cov biomarker.elongation_tractometry_corr_age;
        biomarker.diameter_tractometry_cov biomarker.diameter_tractometry_corr_age
        ];
%% Extract subject-specific values (getsubvalue needs to be updated)
% tbl_slf_sub3 = getsubvalue(3,'slf',sub,protocol_name,slf_mean_f1,slf_mean_f2,slf_mean_f3,slf_mean_d,slf_dispersion2,slf_dispersion3);
% tbl_slf_sub5 = getsubvalue(5,'slf',sub,protocol_name,slf_mean_f1,slf_mean_f2,slf_mean_f3,slf_mean_d,slf_dispersion2,slf_dispersion3);
% tbl_slf_sub20 = getsubvalue(20,'slf',sub,protocol_name,slf_mean_f1,slf_mean_f2,slf_mean_f3,slf_mean_d,slf_dispersion2,slf_dispersion3);
% tbl_slf_sub26 = getsubvalue(26,'slf',sub,protocol_name,slf_mean_f1,slf_mean_f2,slf_mean_f3,slf_mean_d,slf_dispersion2,slf_dispersion3);
% 
% tbl_slf_sub6 = getsubvalue(6,'slf',sub,protocol_name,slf_mean_f1,slf_mean_f2,slf_mean_f3,slf_mean_d,slf_dispersion2,slf_dispersion3);
% tbl_slf_sub13 = getsubvalue(13,'slf',sub,protocol_name,slf_mean_f1,slf_mean_f2,slf_mean_f3,slf_mean_d,slf_dispersion2,slf_dispersion3);
% tbl_slf_sub21 = getsubvalue(21,'slf',sub,protocol_name,slf_mean_f1,slf_mean_f2,slf_mean_f3,slf_mean_d,slf_dispersion2,slf_dispersion3);
% tbl_slf_sub31 = getsubvalue(31,'slf',sub,protocol_name,slf_mean_f1,slf_mean_f2,slf_mean_f3,slf_mean_d,slf_dispersion2,slf_dispersion3);

%% Results visualization - figure 1
slf_xlbl='Fiber orientation dispersion';
slf_ylbl='Fiber detection rate [%]';
slf_ttle2='SLF 2^{nd} fiber';
slf_ttle3='SLF 3^{rd} fiber';
age_lbl='Age [months]';
lgnd_pos = 'northeast';

h(1).fig=figure(1);
set(h(1).fig,'Position',[50 50 1300 1100])
subplot(2,2,1)
draw_graph(slf_dispersion2,slf_prctl_f2,protocol_marker,protocol_order,'scatter',14,2,'ony','offy','n/a',slf_xlbl,slf_ylbl,slf_ttle2,lgnd_pos);
subplot(2,2,2)
draw_graph(slf_dispersion3,slf_prctl_f3,protocol_marker,protocol_order,'scatter',14,2,'ony','offy',protocol_name,slf_xlbl,slf_ylbl,slf_ttle3,lgnd_pos);
subplot(2,2,3)
% draw_graph(age_lin',squeeze(ycrossfit(1,:,:))',protocol_marker,protocol_order,'plot',14,2,'ony','offn','n/a','n/a','n/a','n/a');
draw_graph(age_lin',squeeze(ycrossinvexpfit(1,:,:))',protocol_marker,protocol_order,'plot',14,2,'ony','offn','n/a','n/a','n/a','n/a',lgnd_pos);
draw_graph(age,slf_prctl_f2,protocol_marker,protocol_order,'scatter',14,2,'onn','offy','n/a',age_lbl,slf_ylbl,'n/a',lgnd_pos);
xlim([age_min age_max])
ylim([65 100])
subplot(2,2,4)
% draw_graph(age_lin',squeeze(ycrossfit(2,:,:))',protocol_marker,protocol_order,'plot',14,2,'ony','offn','n/a','n/a','n/a','n/a',lgnd_pos);
draw_graph(age_lin',squeeze(ycrossinvexpfit(2,:,:))',protocol_marker,protocol_order,'plot',14,2,'ony','offn','n/a','n/a','n/a','n/a',lgnd_pos);
draw_graph(age,slf_prctl_f3,protocol_marker,protocol_order,'scatter',14,2,'onn','offy','n/a',age_lbl,slf_ylbl,'n/a',lgnd_pos);
xlim([age_min age_max])
print(fullfile(save_folder,'figure1'), '-dpng', '-r300')
pause(0.2)
%% Results visualization - figure 2
ylbl = {'n/a'};
ylbl = repmat(ylbl,size(yfit,1),size(yfit,2));
ylbl{1,1} = 'Mean diffusivity [*10^{-9}m^2/s]';
ylbl{2,1} = 'Fractional anisotropy';
ylbl{3,1} = 'fsum';
ylbl{4,1} = 'Axial diffusivity [*10^{-9}m^2/s]';
ylbl{5,1} = 'Radial diffusivity [*10^{-9}m^2/s]';
ylbl{6,1} = 'd [*10^{-9}m^2/s]';
ylbl{7,1} = 'NODDI kappa';
ylbl{8,1} = 'Neurite density index';
ylbl{9,1} = 'Orientation dispersion index';

ttle = {'n/a'};
ttle = repmat(ttle,size(yfit,1),size(yfit,2));
ttle{1,1} = 'Superior longitudinal fasciculus';
ttle{1,2} = 'Corticospinal tract';
ttle{1,3} = 'Corpus callosum';
ttle{2,1} = 'Superior longitudinal fasciculus';
ttle{2,2} = 'Corticospinal tract';
ttle{2,3} = 'Corpus callosum';
ttle{7,1} = 'Superior longitudinal fasciculus';
ttle{7,2} = 'Corticospinal tract';
ttle{7,3} = 'Corpus callosum';


h(2).fig=figure(2);
set(h(2).fig,'Position',fig_size_age_dependence)
dmri_pos = [2 3 6];
draw_matrixplot(age,data,age_lin,yfit,dmri_pos,protocol_name,protocol_marker,protocol_order,age_lbl,ylbl,ttle,3,3,[age_min age_max])
print(fullfile(save_folder,'figure2-jhu'), '-dpng', '-r300')
pause(0.2)
%% Results visualization - figure 3
h(3).fig=figure(3);
set(h(3).fig,'Position',fig_size_age_dependence)
dmri_pos = [1 5 4];
draw_matrixplot(age,data,age_lin,yfit,dmri_pos,protocol_name,protocol_marker,protocol_order,age_lbl,ylbl,ttle,3,3,[age_min age_max])
print(fullfile(save_folder,'figure3-jhu'), '-dpng', '-r300')
pause(0.2)
%% Results visualization - figure 4
h(4).fig=figure(4);
set(h(4).fig,'Position',[50 50 1300 1100])
subplot(2,2,1)
p_ttest_slf_cross(:,:,1) = plot_cat_scatter(slf_prctl_f2,protocol_marker,' ',slf_ylbl,slf_ttle2,[63 100],pthr,fntsz,lnwdth,clr_grey,'crossing');
subplot(2,2,2)
p_ttest_slf_cross(:,:,2) = plot_cat_scatter(slf_prctl_f3,protocol_marker,' ','n/a',slf_ttle3,[1 95],pthr,fntsz,lnwdth,clr_grey,'crossing');
subplot(2,2,3)
p_ttest_slf_cross(:,:,3) = plot_cat_scatter(slf_dispersion2,protocol_marker,protocol_name,slf_xlbl,'n/a',[0 0.095],pthr,fntsz,lnwdth,clr_grey,'crossing');
subplot(2,2,4)
p_ttest_slf_cross(:,:,4) = plot_cat_scatter(slf_dispersion3,protocol_marker,protocol_name,'n/a','n/a',[-0.018 0.15],pthr,fntsz,lnwdth,clr_grey,'crossing');
print(fullfile(save_folder,'figure4'), '-dpng', '-r300')
pause(0.2)
%% Results vislualization - figure 5 - FWHM and tSNR
h(5).fig=figure(5);
set(h(5).fig,'Position',[50 50 400 550])
draw_boxplot(fwhm,1,[1.40 2.8],voxel_edge,bmin,bmax);pause(0.1);
draw_boxplot(tsnr,2,[10 34],voxel_edge,bmin,bmax);pause(0.1);
print(fullfile(save_folder,'figure5'), '-dpng', '-r300')
pause(0.2)
%% Results vislualization - figure 6 - SNR SLF and CST
h(6).fig=figure(6);
set(h(6).fig,'Position',[50 50 1300 1100])
draw_boxplot(snr_slf,1,[1 9],voxel_edge,bmin,bmax);pause(0.1);
draw_boxplot(snr_cst,2,[1 6],voxel_edge,bmin,bmax);pause(0.1);
print(fullfile(save_folder,'figure6'), '-dpng', '-r300')
pause(0.2)
%% Results vislualization - figure 7 - SNR CC
h(7).fig=figure(7);
set(h(7).fig,'Position',[50 50 1300 1100])
draw_boxplot(snr_cc,1,[1 7],voxel_edge,bmin,bmax);pause(0.1);
print(fullfile(save_folder,'figure7'), '-dpng', '-r300')
pause(0.2)
%% Results visualization - figure 8 - FA kernels
h(8).fig=figure(8);
set(h(8).fig,'Position',[50 50 1500 550])
draw_kernels(FAx_vec,100*brain_fa_kernel,protocol_marker,[0 0.9],tsnr_label,14,2,'FA','Probability [%]')
print(fullfile(save_folder,'figure8'), '-dpng', '-r300')
pause(0.2)
%% Results visualization - figure 9
h(9).fig=figure(9);
set(h(9).fig,'Position',fig_size_age_dependence)
dmri_pos = [7 8 9];
draw_matrixplot(age,data,age_lin,yfit,dmri_pos,protocol_name,protocol_marker,protocol_order,age_lbl,ylbl,ttle,3,3,[age_min age_max])
print(fullfile(save_folder,'figure9-jhu'), '-dpng', '-r300')
pause(0.2)
%% Results visualization - figure 10-16
measure_pos = [
        3 1 2
        4 5 6
        7 8 9
        11 10 12
%         15 14 16
%         18 17 19
        21 22 26
        24 25 23
        27 28 30
%         13 20 29
        ];

tract_ylbl = {'n/a'};
tract_ylbl = repmat(tract_ylbl,size(tract_data,1),size(tract_data,2));
tract_ylbl(1:end,1) = tract_data_name';

tract_ttle = {'n/a'};
tract_ttle = repmat(tract_ttle,size(tract_data,1),size(tract_data,2));
for ind = [measure_pos(:,1)]'
        tract_ttle{ind,1} = 'Superior longitudinal fasciculus';
        tract_ttle{ind,2} = 'Corticospinal tract';
        tract_ttle{ind,3} = 'Corpus callosum';
end

for ind = 1:size(measure_pos,1)
        h(9+ind).fig=figure(9+ind);
        set(h(9+ind).fig,'Position',fig_size_age_dependence)
        draw_matrixplot(age,tract_data,age_lin,tract_yfit,measure_pos(ind,:),protocol_name,protocol_marker,protocol_order,age_lbl,tract_ylbl,tract_ttle,3,3,[age_min age_max])
        print(fullfile(save_folder,['figure' num2str(9+ind) '-tract']), '-dpng', '-r300')
        pause(0.2)
end
fig_ind = 9+ind;
%% Results visualization - figure 17
h(fig_ind+1).fig=figure(fig_ind+1);
set(h(fig_ind+1).fig,'Position',[10 50 2530 620])
draw_cross_correlation_plot(tract_data,tract_data_name_dsi,tract_tractorder,data,data_name,data_tractorder,lnwdth,fntsz,protocol_marker,protocol_order)
print(fullfile(save_folder,['figure' num2str(fig_ind+1)]), '-dpng', '-r300')
pause(0.2)
%% Results visualization - figure 18-20
p_ttest_dmri_jhu = NaN*ones(2,4,3,size(data,1));
dmri_pos = [2 3 6 1 5 4 7 8 9];

fignum=fig_ind+2;
h(fignum).fig=figure(fignum);
set(h(fignum).fig,'Position',fig_scatterplot_size)
ylimits = [
        0.30 0.49
        0.47 0.60
        0.49 0.66
        0.18 0.45
        0.32 0.50
        0.25 0.52
        1.27 1.41
        1.2 1.7
        1.36 2.1
        ];
y1=1;
y2=3;
p_ttest_dmri_jhu(:,:,:,dmri_pos(y1:y2)) = plot_cat_scatter_loop(data,dmri_pos,dmri_pos,y1,y2,ttle,ylbl,[8 9],0,0,ylimits,'dmri',protocol_name,protocol_marker,pthr,fntsz,lnwdth,clr_grey);
print(fullfile(save_folder,['figure' num2str(fignum) '-jhu']), '-dpng', '-r300')
pause(0.2)

fignum=fig_ind+3;
h(fignum).fig=figure(fignum);
set(h(fignum).fig,'Position',fig_scatterplot_size)
ylimits = [
        0.6 1.00
        0.6 0.87
        0.67 1.07
        0.45 0.82
        0.37 0.6
        0.35 0.72
        1.00 1.355
        1.1 1.45
        1.3 1.8
        ];
y1=4;
y2=6;
p_ttest_dmri_jhu(:,:,:,dmri_pos(y1:y2)) = plot_cat_scatter_loop(data,dmri_pos,dmri_pos,y1,y2,ttle,ylbl,0,0,0,ylimits,'dmri',protocol_name,protocol_marker,pthr,fntsz,lnwdth,clr_grey);
print(fullfile(save_folder,['figure' num2str(fignum) '-jhu']), '-dpng', '-r300')
pause(0.2)

fignum=fig_ind+4;
h(fignum).fig=figure(fignum);
set(h(fignum).fig,'Position',fig_scatterplot_size)
ylimits = [
        0.25 0.40
        0.35 0.72
        0.6 1.5
        0.2 0.55
        0.38 0.72
        0.2 0.7
        0.17 0.25
        0.11 0.18
        0.075 0.13
        ];
y1=7;
y2=9;
p_ttest_dmri_jhu(:,:,:,dmri_pos(y1:y2)) = plot_cat_scatter_loop(data,dmri_pos,dmri_pos,y1,y2,ttle,ylbl,5,[3 4],6,ylimits,'dmri',protocol_name,protocol_marker,pthr,fntsz,lnwdth,clr_grey);
print(fullfile(save_folder,['figure' num2str(fignum) '-jhu']), '-dpng', '-r300')
pause(0.2)
%% Results visualization - figure 21-23 - tractography based dMRI
p_ttest_tract = NaN*ones(2,4,3,size(tract_data,1));
tract_pos = [
        find(strcmp(tract_data_name_dsi,'FA')==1)
        find(strcmp(tract_data_name_dsi,'fsum')==1)
        find(strcmp(tract_data_name_dsi,'d')==1)
        find(strcmp(tract_data_name_dsi,'MD')==1)
        find(strcmp(tract_data_name_dsi,'RD')==1)
        find(strcmp(tract_data_name_dsi,'AD')==1)
        find(strcmp(tract_data_name_dsi,'kappa')==1)
        find(strcmp(tract_data_name_dsi,'ficvf')==1)
        find(strcmp(tract_data_name_dsi,'odi')==1)
        ]';
tractdmri_pos = tract_pos; % FA, fsum, d, MD, RD, AD, kappa, ficvf, odi

fignum=fig_ind+5;
h(fignum).fig=figure(fignum);
set(h(fignum).fig,'Position',fig_scatterplot_size)
ylimits = [
        0.26 0.40
        0.36 0.48
        0.35 0.50
        0.13 0.35
        0.25 0.40
        0.15 0.40
        1.21 1.33
        1.15 1.78
        1.35 1.70
        ];
y1=1;
y2=3;
p_ttest_tract(:,:,:,tract_pos(y1:y2)) = plot_cat_scatter_loop(tract_data,tract_pos,dmri_pos,y1,y2,ttle,ylbl,[1 8],[4 6],0,ylimits,'dmri',protocol_name,protocol_marker,pthr,fntsz,lnwdth,clr_grey);
print(fullfile(save_folder,['figure' num2str(fignum) '-tract']), '-dpng', '-r300')
pause(0.2)

fignum=fig_ind+6;
h(fignum).fig=figure(fignum);
set(h(fignum).fig,'Position',fig_scatterplot_size)
ylimits = [
        0.74 1.01
        0.63 0.98
        0.68 1.05
        0.58 0.85
        0.45 0.75
        0.47 0.8
        1.05 1.31
        0.95 1.42
        1.13 1.51
        ];
y1=4;
y2=6;
p_ttest_tract(:,:,:,tract_pos(y1:y2)) = plot_cat_scatter_loop(tract_data,tract_pos,dmri_pos,y1,y2,ttle,ylbl,0,0,0,ylimits,'dmri',protocol_name,protocol_marker,pthr,fntsz,lnwdth,clr_grey);
print(fullfile(save_folder,['figure' num2str(fignum) '-tract']), '-dpng', '-r300')
pause(0.2)

fignum = fig_ind+7;
h(fignum).fig=figure(fignum);
set(h(fignum).fig,'Position',fig_scatterplot_size)
ylimits = [
        0.24 0.33
        0.27 0.52
        0.46 0.8
        0.24 0.45
        0.35 0.63
        0.23 0.55
        0.24 0.29
        0.18 0.275
        0.17 0.235
        ];
y1=7;
y2=9;
p_ttest_tract(:,:,:,tract_pos(y1:y2)) = plot_cat_scatter_loop(tract_data,tract_pos,dmri_pos,y1,y2,ttle,ylbl,[2 3 8],[4 6],0,ylimits,'dmri',protocol_name,protocol_marker,pthr,fntsz,lnwdth,clr_grey);
print(fullfile(save_folder,['figure' num2str(fignum) '-tract']), '-dpng', '-r300')
pause(0.2)
%% Results visualization - figure 24-27 - tractometry
fignum = fig_ind+8;
h(fignum).fig=figure(fignum);
set(h(fignum).fig,'Position',fig_scatterplot_size)
ylimits = [
        65 100
        105 140
        100 134
        2e5 4.5e5
        5.2e4 1e5
        3e5 5e5
        0.6e6 1.5e6
        1.5e5 3.7e5
        0.95e6 1.85e6
        ];
y1=1;
y2=3;
p_ttest_tract(:,:,:,tractometry_pos(y1:y2)) = plot_cat_scatter_loop(tract_data,tractometry_pos,tractometry_ylbl_pos,y1,y2,ttle,tractometry_ylbl,4,0,0,ylimits,'tractometry',protocol_name,protocol_marker,pthr,fntsz,lnwdth,clr_grey);
print(fullfile(save_folder,['figure' num2str(fignum) '-tract']), '-dpng', '-r300')
pause(0.2)

fignum = fig_ind+9;
h(fignum).fig=figure(fignum);
set(h(fignum).fig,'Position',fig_scatterplot_size)
ylimits = [
        18 45
        64 82
        17 52
        2 3.2
        1.65 1.76
        2.5 6.5
        2.2 3.4
        5.2 7.5
        2.6 3.9
        ];
y1=4;
y2=6;
p_ttest_tract(:,:,:,tractometry_pos(y1:y2)) = plot_cat_scatter_loop(tract_data,tractometry_pos,tractometry_ylbl_pos,y1,y2,ttle,tractometry_ylbl,3,6,0,ylimits,'tractometry',protocol_name,protocol_marker,pthr,fntsz,lnwdth,clr_grey);
print(fullfile(save_folder,['figure' num2str(fignum) '-tract']), '-dpng', '-r300')
pause(0.2)

fignum = fig_ind+10;
h(fignum).fig=figure(fignum);
set(h(fignum).fig,'Position',fig_scatterplot_size)
ylimits = [
        27 34
        17 22.5
        34 44
        2e5 4.4e5
        5e4 9.5e4
        2.5e5 4.5e5
        0.45e4 3.5e4
        100 6000
        0.1e4 10e4
        ];
y1=7;
y2=9;
p_ttest_tract(:,:,:,tractometry_pos(y1:y2)) = plot_cat_scatter_loop(tract_data,tractometry_pos,tractometry_ylbl_pos,y1,y2,ttle,tractometry_ylbl,4,0,0,ylimits,'tractometry',protocol_name,protocol_marker,pthr,fntsz,lnwdth,clr_grey);
print(fullfile(save_folder,['figure' num2str(fignum) '-tract']), '-dpng', '-r300')
pause(0.2)

fignum = fig_ind+11;
h(fignum).fig=figure(fignum);
set(h(fignum).fig,'Position',fig_scatterplot_size)
ylimits = [
        32 44
        20 28
        49 60
        3.4e5 6.6e5
        0.95e5 1.6e5
        4.4e5 7.4e5
        0.5e5 1.3e5
        0.8e4 2.4e4
        0.65e5 1.55e5
        ];
y1=10;
y2=12;
p_ttest_tract(:,:,:,tractometry_pos(y1:y2)) = plot_cat_scatter_loop(tract_data,tractometry_pos,tractometry_ylbl_pos,y1,y2,ttle,tractometry_ylbl,4,0,0,ylimits,'tractometry',protocol_name,protocol_marker,pthr,fntsz,lnwdth,clr_grey);
print(fullfile(save_folder,['figure' num2str(fignum) '-tract']), '-dpng', '-r300')
pause(0.2)
%%
disp('Everything done.')
%% Internal functions
function draw_cross_correlation_plot(xdata,xdata_name,xdata_order,ydata,ydata_name,ydata_order,lnwdth,fntsz,clr,draw_order)
        metric = {'FA','fsum','d','MD','RD','AD','kappa','ndi','odi'};
        trlabel={'slf','cst','cc'};
        
        subpos_vec = [1 2 3 10 11 12 19 20 21 4 5 6 13 14 15 22 23 24 7 8 9 16 17 18 25 26 27];
        ylabel_vec = {'FA' 'n/a' 'n/a' 'fsum' 'n/a' 'n/a' 'd' 'n/a' 'n/a' 'MD' 'n/a' 'n/a' 'RD' 'n/a' 'n/a' 'AD' 'n/a' 'n/a' 'kappa' 'n/a' 'n/a' 'NDI' 'n/a' 'n/a' 'ODI' 'n/a' 'n/a'};
        subpos = 1;
        
        for vr = 1:size(metric,2)
                if strcmp(metric{1,vr},'ndi')
                        xdata_vrpos = strcmp(xdata_name,'ficvf');
                else
                        xdata_vrpos = strcmp(xdata_name,metric{1,vr});
                end
                ydata_vrpos = strcmp(ydata_name,metric{1,vr});
                for tr = 1:size(ydata_order,2)
                        xdata_trpos = strcmp(xdata_order,trlabel{1,tr});
                        ydata_trpos = strcmp(ydata_order,trlabel{1,tr});
                        
                        xmat = squeeze(xdata(xdata_vrpos,xdata_trpos,:,:))';
                        ymat = squeeze(ydata(ydata_vrpos,ydata_trpos,:,:))';
                        data_min = min(min([xmat ymat]));
                        data_max = max(max([xmat ymat]));
                        
                        subplot(3,9,subpos_vec(subpos))
                        plot([data_min data_max],[data_min data_max],'k-.','LineWidth',lnwdth)
                        hold on
                        for pr = draw_order
                                H(pr) = scatter(xmat(:,pr),ymat(:,pr),10,clr{pr,1},'LineWidth',lnwdth);
                        end
                        hold off
                        axis([data_min data_max data_min data_max])
                        grid on
                        if ~strcmp(ylabel_vec{1,subpos},'n/a')
                                ylabel(ylabel_vec{1,subpos})
                        end
                        if subpos_vec(subpos) == 1 || subpos_vec(subpos) == 4 || subpos_vec(subpos) == 7
                                title('SLF')
                        elseif subpos_vec(subpos) == 2 || subpos_vec(subpos) == 5 || subpos_vec(subpos) == 8
                                title('CST')
                        elseif subpos_vec(subpos) == 3 || subpos_vec(subpos) == 6 || subpos_vec(subpos) == 9
                                title('CC')
                        end
                        set(gca,'Fontsize',fntsz,'LineWidth',lnwdth)
                        subpos = subpos + 1;
                end
        end
end

function draw_kernels(xvec,kernels,marker,xlimits,labels,fntsz,lnwdth,xlbl,ylbl)
        x_ax = [xvec(1), xvec, xvec(end:-1:1)];
        for pr = 1:size(kernels,3)
            pdfs = kernels(:,:,pr);
            pdfs_sum = sum(pdfs);
            pdfs(:,isnan(pdfs_sum)) = [];

            pdfs_mean(:,pr) = mean(pdfs,2);
            
            Q=zeros(size(pdfs,1),3);
            for t = 1:size(pdfs,1)            
                Q(t,1) = quantile(pdfs(t,:),0.25); % compute 25th percentile (first quartile)
                Q(t,2) =quantile(pdfs(t,:),0.5); % compute 50th percentile (second quartile)
                Q(t,3) = quantile(pdfs(t,:),0.75); % compute 75th percentile (third quartile)
            end
            kernel_interval = [Q(1,3); Q(:,1); Q(end:-1:1,3)];
            
            fill(x_ax, kernel_interval, 1,....
                'facecolor',marker{pr,1}(1), ...
                'edgecolor','none', ...
                'facealpha', 0.35);
                if pr == 1
                        hold on
                end
        end
        for pr = 1:size(kernels,3)
                H(pr) = plot(xvec,pdfs_mean(:,pr),'-.','Color',marker{pr,1}(1), 'LineWidth', 3);
        end
        hold off
        grid on
%         legend(H([4:6 1:3]),labels)
        xlim(xlimits)
        xlabel(xlbl)
        ylabel(ylbl)
        set(gca,'LineWidth',lnwdth,...
             'FontSize',fntsz)
end

function reproducibility = assess_reproducibility(data,data_id,protocol_name,var_name)
        s = zeros(size(data,4),size(data,1),size(data,2),3);
        for z = 1:size(data,2)
%                 for vr = 1:size(var_name,2)
%                         tbl{1,3+2*(vr-1),z} = var_name{1,vr};
%                 end
                for x = 1:size(data,4)
                        for y = 1:size(data,1)
                                for prt = 1:3
                                        E2shell = squeeze(data(data_id(y),z,prt,x));
                                        E6shell = squeeze(data(data_id(y),z,prt+3,x));
                                        s(x,y,z,prt) = ( 1 - E2shell/E6shell) * 100;
                                end
                        end
                end
        end
       s = squeeze([s(:,:,1,:); s(:,:,2,:); s(:,:,3,:)]);
       reproducibility.mean = squeeze(mean(s,1,'omitnan'));
       reproducibility.std = squeeze(std(s,1,'omitnan'));
       reproducibility.GlobalAbsoluteMean = mean(abs(reproducibility.mean),1);
       reproducibility.GlobalAbsoluteSTD = std(abs(reproducibility.mean),1);
       reproducibility.GlobalAbsoluteMedian = median(abs(reproducibility.mean),1);
       reproducibility.GlobalAbsoluteMin = min(abs(reproducibility.mean),[],1);
       reproducibility.GlobalAbsoluteMax = max(abs(reproducibility.mean),[],1);
       reproducibility.var_name = var_name;
       reproducibility.protocol_name = protocol_name;
end

function [tbl, p_tbl, tbl2, r_mov, p_mov] = build_table(data,data_id,protocol_name,age,movement,var_name)
    tbl = cell(0,0);
    p_tbl = ones(size(data,3),size(data,1),size(data,2));
    r_mov = ones(size(data,3),size(data,1),size(data,2));
    p_mov = ones(size(data,3),size(data,1),size(data,2));
    for z = 1:size(data,2)
            for vr = 1:size(var_name,2)
                    tbl{1,3+2*(vr-1),z} = var_name{1,vr};
            end
        tbl{2,1,z} = 'Mean / STD';
        tbl{8,1,z} = 'CoV [%]';
        tbl{14,1,z} = 'Corr-Age';
        tbl{15,1,z} = 'Corr. / p-value';
        for x = 1:size(data,3)
            tbl{1+x,2,z} = protocol_name{x,1};
            tbl{size(protocol_name,1)+1+x,2,z} = protocol_name{x,1};
            tbl{2*size(protocol_name,1)+1+x,2,z} = protocol_name{x,1};
            for y = 1:size(data,1)
                vec = squeeze(data(data_id(y),z,x,:));
                tbl{1+x,3+2*(y-1),z} = nanmean(vec);
                tbl{1+x,4+2*(y-1),z} = nanstd(vec);
                
                tbl{size(protocol_name,1)+1+x,3+2*(y-1),z} = 100 *  tbl{1+x,4+2*(y-1),z} / tbl{1+x,3+2*(y-1),z};
                
                [r, p_r] = corrcoef(vec,age,'Rows','pairwise');
                tbl{2*size(protocol_name,1)+1+x,3+2*(y-1),z} = r(1,2);
                tbl{2*size(protocol_name,1)+1+x,4+2*(y-1),z} = p_r(1,2);
                if x<3
                    nordic_vec = squeeze(data(data_id(y),z,3,:));
                elseif x>3 && x<6
                    nordic_vec = squeeze(data(data_id(y),z,6,:));
                end
                if x ~=3 && x~=6
                    [~, p_tbl(x,y,z)] = ttest(vec,nordic_vec);
                end
                
                [tmp_r, tmp_p] = corrcoef(vec,movement(:,x),'Rows','Pairwise');
                r_mov(x,y,z) = tmp_r(1,2);
                p_mov(x,y,z) = tmp_p(1,2);
            end
        end
    end
    tbl{1,1,1}='SLF';
    tbl{1,1,2}='CST';
    tbl{1,1,3}='CC';
    
    tbl2 = cell(0,0);
    pos_vec = 1:3;
    if size(data,1) > 1
            for val = 1:size(data,1)-1
                    pos_vec = [pos_vec 2+3*val:3+3*val];
            end
    end
    for ind = 1:size(tbl,3)
            tbl2(1,pos_vec,ind) = tbl(1,2:end,ind);
            tbl2{1,1,ind} = tbl{1,1,ind};
            for ps = 1:size(data,1)
                tbl2{2,2+3*(ps-1),ind} = 'r'; tbl2{2,3+3*(ps-1),ind} = 'p'; tbl2{2,4+3*(ps-1),ind} = 'CoV';
            end
            tbl2(3:8,1,ind) = tbl(2:7,2,ind);
            tbl2(3:8,pos_vec(2:end),ind) = tbl(14:19,3:end,ind);
            tbl2(3:8,[4:3:pos_vec(end)+1],ind) = tbl(8:13,3:2:end-1,ind);
    end
    
    tbl = [tbl(:,:,1); tbl(:,:,2); tbl(:,:,3)];
    tbl2 = [tbl2(:,:,1); tbl2(:,:,2); tbl2(:,:,3)];
    p_tbl = [p_tbl(:,:,1); p_tbl(:,:,2); p_tbl(:,:,3)];
end

function vol = importnifti(nifti_file,gz)
    if gz == 1
        gunzip([nifti_file '.nii.gz']);
    end
    nifti_file_hdr = spm_vol([nifti_file '.nii']);
    vol = spm_read_vols(nifti_file_hdr);
    if gz == 1
        delete([nifti_file '.nii']);
    end
end

function draw_graph(xdata,ydata,marker,order,grph_type,fntsz,lnwdth,callholdon,callholdoff,drawlegend,xlbl,ylbl,ttle,lgnd_pos)
    sctdec = 1;
    H=zeros(1,size(order,2));
    for ind = order
        if size(xdata,2)==1
            xdt = xdata;
        else
            xdt = xdata(:,ind);
        end
        if strcmp(grph_type,'scatter')
            H(ind) = scatter(xdt,ydata(:,ind),150,marker{ind,1},'Linewidth',lnwdth+1);
        elseif strcmp(grph_type,'plot')
            H(ind) = plot(xdt,ydata(:,ind),marker{ind,1}(1),'LineWidth',lnwdth+1);
        end
        if sctdec == 1 && strcmp(callholdon,'ony')
            hold on
            sctdec = 0;
        end            
    end
    if strcmp(callholdoff,'offy')
        hold off
    end
    grid on
    if ~strcmp(ttle,'n/a')
        title(ttle)
    end
    if ~strcmp(ylbl,'n/a')
        ylabel(ylbl)
    end
    if ~strcmp(xlbl,'n/a')
        xlabel(xlbl)
    end
    if ~strcmp(drawlegend,'n/a')
        legend(H,drawlegend,'Location',lgnd_pos)
    end
    set(gca,'FontSize',fntsz,'LineWidth',lnwdth)
end

function draw_matrixplot(xdata,ydata,xdata_lin,ydata_lin,metr_pos,protocol_name,protocol_marker,protocol_order,xlbl,ylbl,ttle,subplotrows,subplotcols,xlimits)
    show_legend = 0;
    ax_ps = 1;
    for metr = metr_pos
        for trct = 1:size(ydata_lin,2)
            lgnd_pos =  'northeast';
            if show_legend == 1 
                    if ((metr == 1 || metr==3) && trct == 1) || (metr==8 && trct == 3)
                        lgnd = protocol_name;
                        if metr == 3 || metr==8
                            lgnd_pos = 'southeast';
                        end
                    else
                        lgnd = 'n/a';
                    end
            else
                    lgnd = 'n/a';
            end
            if metr == metr_pos(end)
                x_lbl = xlbl;
            else
                x_lbl = 'n/a';
            end
            subplot(subplotrows,subplotcols,ax_ps)
            draw_graph(xdata_lin',squeeze(ydata_lin(metr,trct,:,:))',protocol_marker,protocol_order,'plot',14,2,'ony','offn','n/a','n/a','n/a','n/a',lgnd_pos);
            draw_graph(xdata,squeeze(ydata(metr,trct,:,:))',protocol_marker,protocol_order,'scatter',14,2,'onn','offy',lgnd,x_lbl,ylbl{metr,trct},ttle{metr,trct},lgnd_pos);
            xlim(xlimits)
            ax_ps = ax_ps + 1;
        end
    end
end

function p = plot_cat_scatter(data,marker,data_name,ylbl,ttle,ylimits,pthr,fntsz,lnwdth,clr_grey,modality)
        df_thr = 2.5;
        if strcmp(modality,'dmri')
                if ylimits(2)<=0.23
                        psn = 0.0019;
                elseif ylimits(2)<=0.5
                        psn = 0.0038;
                elseif ylimits(2)<=0.7
                        psn = 0.0055;
                elseif ylimits(2)<=0.9
                        psn = 0.0095;
                elseif ylimits(2)<=1.41
                        psn = 0.0100;
                elseif ylimits(2)<=1.8
                        psn = 0.0150;
                else
                        psn = 0.025;
                end
        elseif strcmp(modality,'tractometry')
                if ylimits(2)<=2
                        psn = 0.005;
                elseif ylimits(2)<=5
                        psn = 0.03;
                elseif ylimits(2)<=10
                        psn = 0.06;
                elseif ylimits(2)<=300
                        psn = 0.7;
                elseif ylimits(2)<=7e4
                        psn = 0.06e4;
                elseif ylimits(2)<=1.6e5
                        psn = 0.03e5;
                elseif ylimits(2)<=9e5
                        psn = 0.06e5;
                elseif ylimits(2)<=3e6
                        psn = 0.02e6;
                end
        else
                if ylimits(1)>=10
                        psn = 1;
                elseif ylimits(1)>=1 && ylimits(1)<10
                        psn = 2;
                elseif ylimits(2)<=0.1
                        psn = 0.0022;
                elseif ylimits(2)>0.1 && ylimits(2)<0.5
                        psn = 0.0045;
                end
        end
        xtickval=(1:1:size(data,2))/2;
        nm=size(data,2)/2;
        ypos = [ylimits(1)+4.5*psn ylimits(1)+6*psn];
        data_nm_median = median(data(:,nm),'omitnan' );
        data_2nm_median = median(data(:,2*nm),'omitnan' );
        for ind = 1:nm-1
                [~, p(1,ind)] = ttest(data(:,nm),data(:,ind));
                [~, p(2,ind)] = ttest(data(:,2*nm),data(:,nm+ind));
                
                data_ind_median = median(data(:,ind),'omitnan' );
                data_nmind_median = median(data(:,nm+ind),'omitnan' );
                
                df(1,ind) = 100*(data_nm_median - data_ind_median) / data_ind_median;
                df(2,ind) = 100*(data_2nm_median - data_nmind_median) / data_nmind_median;
        end
        [~, p(1,ind+1)] = ttest(data(:,ind-1),data(:,ind));
        [~, p(2,ind+1)] = ttest(data(:,nm+ind-1),data(:,nm+ind));
        [~, p(1,ind+2)] = ttest(data(:,nm),data(:,2*nm));
        p(2,ind+2) = NaN;
        
        df(1,ind+1) = 100*( median(data(:,ind),'omitnan') - median(data(:,ind-1),'omitnan') ) / median(data(:,ind-1),'omitnan');
        df(2,ind+1) = 100*( median(data(:,nm+ind),'omitnan') - median(data(:,nm+ind-1),'omitnan') ) / median(data(:,nm+ind-1),'omitnan');
        df(1,ind+2) = 100*( median(data(:,nm),'omitnan') - median(data(:,2*nm),'omitnan') ) / median(data(:,2*nm),'omitnan');
        df(2,ind+2) = NaN;

        q15_xpos = [0.46:0.5:(size(data,2)-1)*0.5+0.46; 0.53:0.5:(size(data,2)-1)*0.5+0.53]';
        q234_xpos = [0.29:0.5:(size(data,2)-1)*0.5+0.29; 0.71:0.5:(size(data,2)-1)*0.5+0.71]';

        q_xpos(:,:,1) = q15_xpos;
        q_xpos(:,:,2) = q234_xpos;
        q_xpos(:,:,3) = q234_xpos;
        q_xpos(:,:,4) = q234_xpos;
        q_xpos(:,:,5) = q15_xpos;
        data_Cinterval = zeros(size(data,2),5);
        for ind = 1:size(data,2)
                data_Cinterval(ind,:) = quantile(data(:,ind),[0.025 0.25 0.50 0.75 0.975]);
        end
    
    for qr = 1:size(data_Cinterval,2)
        plot(q_xpos(:,:,qr)',[data_Cinterval(:,qr) data_Cinterval(:,qr)]','k','LineWidth',lnwdth+1);
        if qr == 1
            hold on
        end
    end
    plot([q_xpos(:,1,2) q_xpos(:,1,4)]',[data_Cinterval(:,2) data_Cinterval(:,4)]','k','LineWidth',lnwdth+1);
    plot([q_xpos(:,2,2) q_xpos(:,2,4)]',[data_Cinterval(:,2) data_Cinterval(:,4)]','k','LineWidth',lnwdth+1);
    plot([q_xpos(:,1,1)+0.035 q_xpos(:,1,1)+0.035]',[data_Cinterval(:,1) data_Cinterval(:,2)]','k','LineWidth',lnwdth+1);
    plot([q_xpos(:,1,1)+0.035 q_xpos(:,1,1)+0.035]',[data_Cinterval(:,4) data_Cinterval(:,5)]','k','LineWidth',lnwdth+1);
    for ind = 1:size(data,2)
        scatter(ind*ones(size(data,1),1)/2,data(:,ind),500, [marker{ind,1}(1) '.'], 'jitter','on', 'jitterAmount', 0.135,'MarkerEdgeAlpha',0.7,'MarkerFaceAlpha',0.7);
    end
    for pr = 1:2
        if p(pr,1)<pthr && p(pr,2)<pthr && min(abs(df(pr,1:2)))>df_thr
            ptext = get_ptext(max(p(pr,[1 2])),'le');
            text(xtickval(3*(pr-1)+(nm-1)),ylimits(1)+2*psn,ptext,'HorizontalAlignment','Center','FontSize',fntsz,'Color',clr_grey)         
            for lr =1:nm
                xpos = xtickval(3*(pr-1)+lr);
                plot([xpos xpos],ypos,'Color',clr_grey,'LineWidth',lnwdth)
                if lr==1
                    plot([xpos xpos+nm/3],[ypos(1) ypos(1)],'Color',clr_grey,'LineWidth',lnwdth)
                elseif lr==2
                    plot([xpos xpos],ypos-1.5*psn,'Color',clr_grey,'LineWidth',lnwdth)
                end
            end
%         elseif p(pr,1)<pthr || p(pr,2)<pthr 
%                 [pval, ppos] = min(p(pr,[1 2]));
%                 ptext = get_ptext(pval,'eq');
%                 text(xtickval(3*(pr-1)+(nm-1)),ylimits(1)+2*psn,ptext,'HorizontalAlignment','Center','FontSize',fntsz,'Color',clr_grey)
%                 for lr = [ppos nm]
%                     xpos = xtickval(3*(pr-1)+lr);
%                     plot([xpos xpos],ypos,'Color',clr_grey,'LineWidth',lnwdth)
%                     if lr ~= nm
%                         plot([xpos xpos+nm/3],[ypos(1) ypos(1)],'Color',clr_grey,'LineWidth',lnwdth)
%                         plot([xtickval(3*(pr-1)+2) xtickval(3*(pr-1)+2)],ypos-1.5*psn,'Color',clr_grey,'LineWidth',lnwdth)
%                     end
%                 end
        end
        if p(pr,3)<pthr && abs(df(pr,3))>df_thr
            ptext = get_ptext(p(pr,3),'eq');
            pxpos=3*(pr-1)/2+0.75;
            text(pxpos,ylimits(2)-5*psn,ptext,'HorizontalAlignment','Center','FontSize',fntsz,'Color',clr_grey)
            plot([pxpos pxpos],[ylimits(2)-7.5*psn ylimits(2)-6.0*psn],'Color',clr_grey,'LineWidth',lnwdth)
            plot([xtickval(3*(pr-1)+1) xtickval(3*(pr-1)+2)],[ylimits(2)-7.5*psn ylimits(2)-7.5*psn],'Color',clr_grey,'LineWidth',lnwdth)
            for lr = 1:2
                plot([xtickval(3*(pr-1)+lr) xtickval(3*(pr-1)+lr)],[ylimits(2)-9.0*psn ylimits(2)-7.5*psn],'Color',clr_grey,'LineWidth',lnwdth)
            end
        end
    end
    if p(1,end)<pthr && abs(df(1,end))>df_thr
        ptext = get_ptext(p(1,end),'eq');
        text(xtickval(nm+2)-0.25,ylimits(2)-1*psn,ptext,'HorizontalAlignment','Center','FontSize',fntsz,'Color',clr_grey)
        for pr = 1:2
            plot([xtickval(pr*nm) xtickval(pr*nm)],[ylimits(2)-4.5*psn ylimits(2)-3.0*psn],'Color',clr_grey,'LineWidth',lnwdth)
        end
        plot([xtickval(nm) xtickval(pr*nm)],[ylimits(2)-3.0*psn ylimits(2)-3.0*psn],'Color',clr_grey,'LineWidth',lnwdth)
        plot([xtickval(nm+2)-0.25 xtickval(nm+2)-0.25],[ylimits(2)-3.0*psn ylimits(2)-2.0*psn],'Color',clr_grey,'LineWidth',lnwdth)
    end
    hold off
    grid on
    xlim([min(q_xpos(:))-0.09 max(q_xpos(:))+0.09])
    ylim(ylimits)
%     if ~strcmp(loc,' ') && isempty(seiz_risk)
%             legend([H1, H2],{'median value','complicated cases'},'location',loc)
%     elseif ~strcmp(loc,' ') && ~isempty(seiz_risk)
%             legend([H1, H2, H3],{'median value','complicated cases',['thr=' num2str(seiz_risk(1,1),'%10.2f') ';SE=' num2str(seiz_risk(1,2),'%10.1f') '%;SP=' num2str(seiz_risk(1,3),'%10.1f') '%']},'location',loc)
%     elseif strcmp(loc,' ') && ~isempty(seiz_risk)
%             legend(H3,{['thr=' num2str(seiz_risk(1,1),'%10.2f') ';SE=' num2str(seiz_risk(1,2),'%10.1f') '%;SP=' num2str(seiz_risk(1,3),'%10.1f') '%']},'location','northeast')
%     end
    if ~strcmp(ylbl,'n/a')
        ylabel(ylbl)
    end
    if ~strcmp(ttle,'n/a')
        title(ttle)
    end
    set(gca,'XTick',xtickval,...
             'XTickLabel',data_name,...
             'TickLength',[0 0],'LineWidth',lnwdth,...
             'FontSize',fntsz)
     if ~strcmp(data_name,' ')
        xtickangle(30)
     end
end

function ptext = get_ptext(p,cnd)
    if p<0.0001
        ptext='p<0.0001';
    elseif strcmp(cnd,'eq')
        ptext=['p=' num2str(p,'%.4f')];
    else
        ptext=['p≤' num2str(p,'%.4f')];
    end
end

function m=nmi_eval(x,y)
    nan_pos = isnan(y) | isnan(x);
    x(nan_pos)=[];
    y(nan_pos) = [];
    x=round(11*((x-min(x))/(max(x)-min(x))));
    y=round(11*((y-min(y))/(max(y)-min(y))));
    m = nmi(x,y);
end

function tract = build_tractography_measurements(table_folder,basename,tract_name,protocol,tract_voxel_ratio)
        tract.name = tract_name;
        if tract_voxel_ratio == 4
                dsi_basename = 'dsistudio';
        else
                dsi_basename = ['dsistudio-tract_voxel_ratio-' num2str(tract_voxel_ratio)];
        end
        for ind = 1:size(basename,1)
                t = tdfread(fullfile(table_folder,[basename{ind,1} '_' dsi_basename '_' tract_name '.tsv']));
                tract.SUBID(:,ind) = cellstr(t.SUBID);
                tract.number_of_tracts(:,ind) = t.number_of_tracts;
                tract.mean_length_mm(:,ind) = t.mean_length_mm;
                tract.span_mm(:,ind) = t.span_mm;
                tract.curl(:,ind) = t.curl;
                tract.elongation(:,ind) = t.elongation;
                tract.diameter_mm(:,ind) = t.diameter_mm;
                tract.volume_mm3(:,ind) = t.volume_mm3;
                tract.trunk_volume_mm3(:,ind) = t.trunk_volume_mm3;
                tract.branch_volume_mm3(:,ind) = t.branch_volume_mm3;
                tract.total_surface_area_mm2(:,ind) = t.total_surface_area_mm2;
                tract.total_radius_of_end_regions_mm(:,ind) = t.total_radius_of_end_regions_mm;
                tract.total_area_of_end_regions_mm2(:,ind) = t.total_area_of_end_regions_mm2;
                tract.irregularity(:,ind) = t.irregularity;
                tract.area_of_end_region_1_mm2(:,ind) = t.area_of_end_region_1_mm2;
                tract.radius_of_end_region_1_mm(:,ind) = t.radius_of_end_region_1_mm;
                tract.irregularity_of_end_region_1(:,ind) = t.irregularity_of_end_region_1;
                tract.area_of_end_region_2_mm2(:,ind) = t.area_of_end_region_2_mm2;
                tract.radius_of_end_region_2_mm(:,ind) = t.radius_of_end_region_2_mm;
                tract.irregularity_of_end_region_2(:,ind) = t.irregularity_of_end_region_2;
                tract.qa(:,ind) = t.qa;
                tract.FA(:,ind) = t.FA;
                tract.fsum(:,ind) = t.fsum;
                tract.AD(:,ind) = t.AD*1000;
                tract.MD(:,ind) = t.MD*1000;
                tract.RD(:,ind) = t.RD*1000;
                tract.d(:,ind) = t.d*1000;
                tract.kappa(:,ind) = t.kappa;
                tract.ficvf(:,ind) = t.ficvf;
                tract.fiso(:,ind) = t.fiso;
                tract.odi(:,ind) = t.odi;
                tract.fulldataFA(:,ind) = t.fulldataFA;
                tract.fulldataAD(:,ind) = t.fulldataAD*1000;
                tract.fulldataMD(:,ind) = t.fulldataMD*1000;
                tract.fulldataRD(:,ind) = t.fulldataRD*1000;
        end
        tract.protocol = protocol';
end

function [tractometry, data, data_name] = merge_tractography_measurements(tract,keyword)
        tractometry.name = keyword;
        pos = contains({tract.name}',keyword);
        pos_1st = find(pos==1,1);
        subid = tract(pos_1st,1).SUBID; tractometry.SUBID = subid;
        
        x = size(subid,1); y = size(subid,2); z = sum(pos);
        
        vol = [tract(pos,1).volume_mm3];vol = reshape(vol,x,y,z);
        tractometry.volume_mm3 = sum(vol,3);
        data(1,1,:,:) = tractometry.volume_mm3';
        
        tractometry.number_of_tracts = merge_tract_values([tract(pos,1).number_of_tracts],x,y,z,vol,tractometry.volume_mm3,'sum'); data(2,1,:,:) = tractometry.number_of_tracts';
        tractometry.mean_length_mm = merge_tract_values([tract(pos,1).mean_length_mm],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(3,1,:,:) = tractometry.mean_length_mm';
        tractometry.span_mm = merge_tract_values([tract(pos,1).span_mm],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(4,1,:,:) = tractometry.span_mm';
        tractometry.curl = merge_tract_values([tract(pos,1).curl],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(5,1,:,:) = tractometry.curl';
        tractometry.elongation = merge_tract_values([tract(pos,1).elongation],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(6,1,:,:) = tractometry.elongation';
        tractometry.diameter_mm = merge_tract_values([tract(pos,1).diameter_mm],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(7,1,:,:) = tractometry.diameter_mm';
        tractometry.trunk_volume_mm3 = merge_tract_values([tract(pos,1).trunk_volume_mm3],x,y,z,vol,tractometry.volume_mm3,'sum'); data(8,1,:,:) = tractometry.trunk_volume_mm3';
        tractometry.branch_volume_mm3 = merge_tract_values([tract(pos,1).branch_volume_mm3],x,y,z,vol,tractometry.volume_mm3,'sum'); data(9,1,:,:) = tractometry.branch_volume_mm3';
        tractometry.total_surface_area_mm2 = merge_tract_values([tract(pos,1).total_surface_area_mm2],x,y,z,vol,tractometry.volume_mm3,'sum'); data(10,1,:,:) = tractometry.total_surface_area_mm2';
        tractometry.total_radius_of_end_regions_mm = merge_tract_values([tract(pos,1).total_radius_of_end_regions_mm],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(11,1,:,:) = tractometry.total_radius_of_end_regions_mm';
        tractometry.total_area_of_end_regions_mm2 = merge_tract_values([tract(pos,1).total_area_of_end_regions_mm2],x,y,z,vol,tractometry.volume_mm3,'sum'); data(12,1,:,:) = tractometry.total_area_of_end_regions_mm2';
        tractometry.irregularity = merge_tract_values([tract(pos,1).irregularity],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(13,1,:,:) = tractometry.irregularity';
        tractometry.area_of_end_region_1_mm2 = merge_tract_values([tract(pos,1).area_of_end_region_1_mm2],x,y,z,vol,tractometry.volume_mm3,'sum'); data(14,1,:,:) = tractometry.area_of_end_region_1_mm2';
        tractometry.radius_of_end_region_1_mm = merge_tract_values([tract(pos,1).radius_of_end_region_1_mm],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(15,1,:,:) = tractometry.radius_of_end_region_1_mm';
        tractometry.irregularity_of_end_region_1 = merge_tract_values([tract(pos,1).irregularity_of_end_region_1],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(16,1,:,:) = tractometry.irregularity_of_end_region_1';
        tractometry.area_of_end_region_2_mm2 = merge_tract_values([tract(pos,1).area_of_end_region_2_mm2],x,y,z,vol,tractometry.volume_mm3,'sum'); data(17,1,:,:) = tractometry.area_of_end_region_2_mm2';
        tractometry.radius_of_end_region_2_mm = merge_tract_values([tract(pos,1).radius_of_end_region_2_mm],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(18,1,:,:) = tractometry.radius_of_end_region_2_mm';
        tractometry.irregularity_of_end_region_2 = merge_tract_values([tract(pos,1).irregularity_of_end_region_2],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(19,1,:,:) = tractometry.irregularity_of_end_region_2';
        tractometry.qa = merge_tract_values([tract(pos,1).qa],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(20,1,:,:) = tractometry.qa';
        tractometry.FA = merge_tract_values([tract(pos,1).FA],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(21,1,:,:) = tractometry.FA';
        tractometry.fsum = merge_tract_values([tract(pos,1).fsum],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(22,1,:,:) = tractometry.fsum';
        tractometry.AD = merge_tract_values([tract(pos,1).AD],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(23,1,:,:) = tractometry.AD';
        tractometry.MD = merge_tract_values([tract(pos,1).MD],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(24,1,:,:) = tractometry.MD';
        tractometry.RD = merge_tract_values([tract(pos,1).RD],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(25,1,:,:) = tractometry.RD';
        tractometry.d = merge_tract_values([tract(pos,1).d],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(26,1,:,:) = tractometry.d';
        tractometry.kappa = merge_tract_values([tract(pos,1).kappa],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(27,1,:,:) = tractometry.kappa';
        tractometry.ficvf = merge_tract_values([tract(pos,1).ficvf],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(28,1,:,:) = tractometry.ficvf';
        tractometry.fiso = merge_tract_values([tract(pos,1).fiso],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(29,1,:,:) = tractometry.fiso';
        tractometry.odi = merge_tract_values([tract(pos,1).odi],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(30,1,:,:) = tractometry.odi';
        tractometry.fulldataFA = merge_tract_values([tract(pos,1).fulldataFA],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(31,1,:,:) = tractometry.fulldataFA';
        tractometry.fulldataAD = merge_tract_values([tract(pos,1).fulldataAD],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(32,1,:,:) = tractometry.fulldataAD';
        tractometry.fulldataMD = merge_tract_values([tract(pos,1).fulldataMD],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(33,1,:,:) = tractometry.fulldataMD';
        tractometry.fulldataRD = merge_tract_values([tract(pos,1).fulldataRD],x,y,z,vol,tractometry.volume_mm3,'weighted-average'); data(34,1,:,:) = tractometry.fulldataRD';
        
        data_name = fieldnames(tractometry)';
        data_name = data_name(1,3:end);
        
        tractometry.protocol = tract(pos_1st,1).protocol;
end

function measurement = merge_tract_values(tract_values,x,y,z,weight,weight_sum,how_merge)
        tract_values = reshape(tract_values,x,y,z);
        if strcmp(how_merge,'weighted-average')
                tract_values = weight .* tract_values ./ repmat(weight_sum,1,1,z);
        end
        measurement = sum(tract_values,3);
end

function measure = build_measurements(table_folder,filename,label,metric)
    measure.bvals = [0 500 1000 1500 2000 2500 3000];
    for ind = 1:size(filename,1)
        t = tdfread(fullfile(table_folder,filename{ind,1}));
        measure.SUBID(:,ind) = cellstr(t.SUBID);
        measure.data(:,1,ind) = t.b0;
        if strcmp(label{ind,1}(1:6),'6shell')
            measure.data(:,2,ind) = t.b500;
            measure.data(:,3,ind) = t.b1000;
        else
            measure.data(:,2,ind) = NaN*ones(size(t.b0));
            measure.data(:,3,ind) = NaN*ones(size(t.b0));
        end
        measure.data(:,4,ind) = t.b1500;
        if strcmp(label{ind,1}(1:6),'6shell')
            measure.data(:,5,ind) = t.b2000;
            measure.data(:,6,ind) = t.b2500;
        else
            measure.data(:,5,ind) = NaN*ones(size(t.b0));
            measure.data(:,6,ind) = NaN*ones(size(t.b0));
        end
        measure.data(:,7,ind) = t.b3000;
        measure.label{1,ind} = label{ind,1};
    end
    measure.metric = metric;
    measure.data(strcmp(measure.SUBID(:,1),'20180531-ST001-MNBCP470431-v06-1-24mo'),:,4:6) = NaN;
    
    change = zeros(4,2);
    for ind = 1:2
            data3 = measure.data(:,:,3); data3=data3(:);
            data6 = measure.data(:,:,6); data6=data6(:);
            data1 = measure.data(:,:,ind); data1=data1(:);
            data4 = measure.data(:,:,ind+3); data4=data4(:);
            df1 = 100* ( data3 ./ data1 - 1 );
            df4 = 100* ( data6 ./ data4 - 1 );
            change(ind,1) = nanmean(df1);
            change(ind+2,1) = nanmean(df4);
            change(ind,2) = nanstd(df1);
            change(ind+2,2) = nanstd(df4);
    end
    measure.relchange = change;
end

function draw_boxplot(measure,sb,ylimits,voxel_edge,bmin,bmax)
     xtickpos_6shell=[2 6 10 14 18 22 26];
    color1 = [
            1 0 0
            1 1 0
            0 1 0
            ];
    xtickpos_2shell=[2 6 10];
    color2 = [
            0 0 0
            1 0 1
            0 1 1
            ];    
    
    color = repmat(color1,size(measure.data,2),1);
    group_num = 1;
    data = [];
    group = [];
    for bvl = 1:size(measure.data,2)
        for prt = 1:3
            data = [data; squeeze(measure.data(:,bvl,prt))];
            group = [group; group_num*ones(size(measure.data,1),1)];
            group_num = group_num + 1;
        end
    end
    if ~strcmp(measure.metric,'FWHM [mm]') && ~strcmp(measure.metric,'tSNR')
            subplot(2,5,(sb-1)*5+[3:5])
    else
            subplot(2,2,(sb-1)*2+2)
    end
    hold on
%     if strcmp(measure.metric,'FWHM [mm]')
%         draw_voxel_body_diagonal(voxel_edge,bmin,bmax,median(xtickpos_6shell));
%     end
    if sb == 1
        xticklbl=' ';
        title('6-shell')
    elseif sb == 2
        xticklbl=bmin:500:bmax;
        xlabel('b [s/mm^2]')
    end
    boxplot_graph(data,group,[ 1:3 5:7 9:11 13:15 17:19 21:23 25:27], xtickpos_6shell,xticklbl,color,ylimits)
    if strcmp(measure.metric,'FWHM [mm]') || strcmp(measure.metric,'tSNR')
            xlim([0.5 3.5])
    end
%     if sb == 2 && strcmp(measure.metric,'tSNR')
%             draw_boxplot_legend(measure.label,[color1(end:-1:1,:); color2(end:-1:1,:)],'northeast')
%     end
    hold off
    pause(0.1)
    
    color = repmat(color2,3,1);
    group_num = 1;
    data = [];
    group = [];
    for bvl = 1:3:size(measure.data,2)
        for prt = 4:6
            data = [data; squeeze(measure.data(:,bvl,prt))];
            group = [group; group_num*ones(size(measure.data,1),1)];
            group_num = group_num + 1;
        end
    end
    if ~strcmp(measure.metric,'FWHM [mm]') && ~strcmp(measure.metric,'tSNR')
            subplot(2,5,(sb-1)*5+[1:2])
    else
            subplot(2,2,(sb-1)*2+1)
    end
    hold on
%     if strcmp(measure.metric,'FWHM [mm]')
%         draw_voxel_body_diagonal(voxel_edge,bmin,bmax,median(xtickpos_2shell))     
%     end
     if sb == 1
        title('2-shell')
        xticklbl=' ';
    elseif sb == 2
        xticklbl=bmin:1500:bmax;
        xlabel('b [s/mm^2]')
    end
    boxplot_graph(data,group,[ 1:3 5:7 9:11], xtickpos_2shell,xticklbl,color,ylimits)
    if strcmp(measure.metric,'FWHM [mm]') || strcmp(measure.metric,'tSNR')
            xlim([0.5 3.5])
    end
%     if strcmp(measure.metric,'Inverse noise variance (CC)') || strcmp(measure.metric,'Inverse noise variance (CST)')
%             draw_boxplot_legend(measure.label,[color1(end:-1:1,:); color2(end:-1:1,:)],'northwest')
%     end
    ylabel(measure.metric)
    hold off
end

function boxplot_graph(data,group,positions,xpos,xticklbl,color,ylimits)
    color_reverse = color(end:-1:1,:);
    bh=boxplot(data,group,'positions',positions);
    grid on
    set(gca,'xtick',xpos,'xticklabel',xticklbl,'FontSize',14,'LineWidth',2)
    hf = findobj(gca,'Tag','Box');
    for j=1:length(hf)
       patch(get(hf(j),'XData'),get(hf(j),'YData'),color(j,:),'FaceAlpha',.65);
    end
    for i=1:size(bh,1) % <- # graphics handles/x
        for j = 1:size(bh,2)
               if i == 1 || i == 2
                        set(bh(i,j),'linewidth',2,'Color',color_reverse(j,:),'LineStyle','-');
               elseif i == 3 || i == 4
                       set(bh(i,j),'linewidth',3,'Color','k','LineStyle','-');
               elseif i == 7
                       set(bh(i,j),'Marker','.','MarkerSize',9);
                elseif i ~= 6
                        set(bh(i,j),'linewidth',2,'Color',color_reverse(j,:));
                else
                        set(bh(i,j),'linewidth',2,'Color',[0 0 0]);
               end
                pause(.05);
        end
    end
    ylim(ylimits)
end

function draw_voxel_body_diagonal(voxel_edge,bmin,bmax,xpos_text)
    clr=[0.6 0.6 0.6];
    body_diag = voxel_edge*sqrt(3);
    face_diag = voxel_edge*sqrt(2);
    plot([bmin-200 bmax+200],[body_diag body_diag],'-.','LineWidth',3,'Color',clr);
    plot([bmin-200 bmax+200],[face_diag face_diag],'-.','LineWidth',3,'Color',clr);
    text(xpos_text,1.03*body_diag,'Voxel body diagonal','Color',clr,'HorizontalAlignment','Center','FontSize',14)
    text(xpos_text,1.03*face_diag,'Voxel face diagonal','Color',clr,'HorizontalAlignment','Center','FontSize',14)
end

function draw_boxplot_legend(lbls,clr,loc)
    for ind = 1:size(clr,1)
        H(1,ind) = plot([-2 -2],[-2 -2],'-','Color',clr(ind,:),'LineWidth',10);
    end
    legend(H,lbls,'Location',loc)
end

function tract_data_name = correct_tract_data_name(tract_data_name)
        for ind = 1:size(tract_data_name,2)
                if strcmp(tract_data_name{1,ind},'number_of_tracts')
                        tract_data_name{1,ind} = 'Number of streamlines';
                end
                if length(tract_data_name{1,ind})>2
                        if strcmp(tract_data_name{1,ind}(end-2:end),'mm3')
                                tract_data_name{1,ind}(end-2:end+3) = '[mm^3]';
                        elseif strcmp(tract_data_name{1,ind}(end-2:end),'mm2')
                                tract_data_name{1,ind}(end-2:end+3) = '[mm^2]';
                        elseif strcmp(tract_data_name{1,ind}(end-1:end),'mm')
                                        tract_data_name{1,ind}(end-1:end+2) = '[mm]';
                        end
                elseif length(tract_data_name{1,ind})>1 
                        if strcmp(tract_data_name{1,ind}(end-1:end),'mm')
                                        tract_data_name{1,ind}(end-1:end+2) = '[mm]';
                        end           
                end
                if ~strcmp(tract_data_name{1,ind},'fsum') && ~strcmp(tract_data_name{1,ind},'ficvf') && ~strcmp(tract_data_name{1,ind},'fiso') && ~strcmp(tract_data_name{1,ind},'odi') && ~strcmp(tract_data_name{1,ind},'kappa') && ~strcmp(tract_data_name{1,ind},'d') && ~strcmp(tract_data_name{1,ind},'qa')
                                tract_data_name{1,ind}(1) = upper(tract_data_name{1,ind}(1));
                end
                if strcmp(tract_data_name{1,ind},'ficvf')
                        tract_data_name{1,ind} = 'Neurite density index';
                elseif strcmp(tract_data_name{1,ind},'odi')
                        tract_data_name{1,ind} = 'Orientation dispersion index';
                elseif strcmp(tract_data_name{1,ind},'kappa')
                        tract_data_name{1,ind} = 'NODDI kappa';
                elseif strcmp(tract_data_name{1,ind},'d')
                        tract_data_name{1,ind} = [tract_data_name{1,ind} ' [*10^{-9}m^2/s]'];
                elseif strcmp(tract_data_name{1,ind},'AD')
                        tract_data_name{1,ind} = 'Axial diffusivity [*10^{-9}m^2/s]';
                elseif strcmp(tract_data_name{1,ind},'MD')
                        tract_data_name{1,ind} = 'Mean diffusivity [*10^{-9}m^2/s]';
                elseif strcmp(tract_data_name{1,ind},'RD')
                        tract_data_name{1,ind} = 'Radial diffusivity [*10^{-9}m^2/s]';
                elseif strcmp(tract_data_name{1,ind},'FA')
                        tract_data_name{1,ind} = 'Fractional anisotropy';
                end
                tract_data_name{1,ind}(tract_data_name{1,ind}=='_') = ' ';    
        end
end

function r_stat = estimate_corr_stat(r)
        prnum = size(r,1)/2;
        
        for pr = 1:prnum
                rr = r([pr pr+prnum],:,:);
                rr = rr(:);
                r_stat(1,3+2*(pr-1)) = mean(abs(rr),'omitnan');
                r_stat(1,4+2*(pr-1)) = std(abs(rr),'omitnan');
                
                rr_all(:,pr) = rr;
        end 
        r_stat(1,1) = mean(abs(rr_all(:)),'omitnan');
        r_stat(1,2) = std(abs(rr_all(:)),'omitnan');
end

function st = tractometry_stats(cov_mat,corr_mat,r_mov)
        cov_online = cov_mat(1:3:end-2,:);
        cov_offline = cov_mat(2:3:end-1,:);
        cov_nordic = cov_mat(3:3:end,:);     
        corr_online = corr_mat(1:3:end-2,:);
        corr_offline = corr_mat(2:3:end-1,:);
        corr_nordic = corr_mat(3:3:end,:);       
        st(1,:) = estimate_expectation(cov_mat,cov_online,cov_offline,cov_nordic);
        st(2,:) = estimate_expectation(corr_mat,corr_online,corr_offline,corr_nordic);
        st(3,:) = estimate_corr_stat(r_mov);
end

function st = estimate_expectation(mat,online,offline,nordic)
        st(1,1) = mean(mat(:),'omitnan');
        st(1,2) = std(mat(:),'omitnan');
        st(1,3) = mean(online(:),'omitnan');
        st(1,4) = std(online(:),'omitnan');
        st(1,5) = mean(offline(:),'omitnan');
        st(1,6) = std(offline(:),'omitnan');
        st(1,7) = mean(nordic(:),'omitnan');
        st(1,8) = std(nordic(:),'omitnan');
end

function [cov_stat, corr_stat] = compare_atlas_with_tractography(cov_jhu,cov_tract,corr_jhu,corr_tract,r_mov_jhu,r_mov_tract)
        cov_diff = cov_tract - cov_jhu;
        cov_jhu_online = cov_jhu(1:3:end-2,:);
        cov_jhu_offline = cov_jhu(2:3:end-1,:);
        cov_jhu_nordic = cov_jhu(3:3:end,:);
        cov_tract_online = cov_tract(1:3:end-2,:);
        cov_tract_offline = cov_tract(2:3:end-1,:);
        cov_tract_nordic = cov_tract(3:3:end,:);
        cov_diff_online = cov_tract_online - cov_jhu_online;
        cov_diff_offline = cov_tract_offline - cov_jhu_offline;
        cov_diff_nordic = cov_tract_nordic - cov_jhu_nordic;


        cov_stat(1,1) = mean(cov_jhu(:),'omitnan');
        cov_stat(1,2) = std(cov_jhu(:),'omitnan');
        cov_stat(2,1) = mean(cov_tract(:),'omitnan');
        cov_stat(2,2) = std(cov_tract(:),'omitnan');
        cov_stat(3,1) = mean(cov_diff(:),'omitnan');
        cov_stat(3,2) = std(cov_diff(:),'omitnan');
        [~, cov_stat(4,1)] = ttest(cov_jhu(:),cov_tract(:));
        cov_stat(4,2) = NaN;
        cov_stat(5,1) = median(cov_jhu(:),'omitnan');
        cov_stat(5,2) = NaN;
        cov_stat(6,1) = min(cov_jhu(:));
        cov_stat(6,2) = max(cov_jhu(:));
        cov_stat(7,1) = median(cov_tract(:),'omitnan');
        cov_stat(7,2) = NaN;
        cov_stat(8,1) = min(cov_tract(:));
        cov_stat(8,2) = max(cov_tract(:));

        cov_stat(1,3) = mean(cov_jhu_online(:),'omitnan');
        cov_stat(1,4) = std(cov_jhu_online(:),'omitnan');
        cov_stat(1,5) = mean(cov_jhu_offline(:),'omitnan');
        cov_stat(1,6) = std(cov_jhu_offline(:),'omitnan');
        cov_stat(1,7) = mean(cov_jhu_nordic(:),'omitnan');
        cov_stat(1,8) = std(cov_jhu_nordic(:),'omitnan');

        cov_stat(2,3) = mean(cov_tract_online(:),'omitnan');
        cov_stat(2,4) = std(cov_tract_online(:),'omitnan');
        cov_stat(2,5) = mean(cov_tract_offline(:),'omitnan');
        cov_stat(2,6) = std(cov_tract_offline(:),'omitnan');
        cov_stat(2,7) = mean(cov_tract_nordic(:),'omitnan');
        cov_stat(2,8) = std(cov_tract_nordic(:),'omitnan');

        cov_stat(3,3) = mean(cov_diff_online(:),'omitnan');
        cov_stat(3,4) = std(cov_diff_online(:),'omitnan');
        cov_stat(3,5) = mean(cov_diff_offline(:),'omitnan');
        cov_stat(3,6) = std(cov_diff_offline(:),'omitnan');
        cov_stat(3,7) = mean(cov_diff_nordic(:),'omitnan');
        cov_stat(3,8) = std(cov_diff_nordic(:),'omitnan');

        [~, cov_stat(4,3)] = ttest(cov_jhu_online(:),cov_tract_online(:));
        cov_stat(4,4) = NaN;
        [~, cov_stat(4,5)] = ttest(cov_jhu_offline(:),cov_tract_offline(:));
        cov_stat(4,6) = NaN;
        [~, cov_stat(4,7)] = ttest(cov_jhu_nordic(:),cov_tract_nordic(:));
        cov_stat(4,8) = NaN;
        
        cov_stat(5,3) = median(cov_jhu_online(:),'omitnan');
        cov_stat(5,4) = NaN;
        cov_stat(5,5) = median(cov_jhu_offline(:),'omitnan');
        cov_stat(5,6) = NaN;
        cov_stat(5,7) = median(cov_jhu_nordic(:),'omitnan');
        cov_stat(5,8) = NaN;
        
        cov_stat(6,3) = min(cov_jhu_online(:));
        cov_stat(6,4) = max(cov_jhu_online(:));
        cov_stat(6,5) = min(cov_jhu_offline(:));
        cov_stat(6,6) = max(cov_jhu_offline(:));
        cov_stat(6,7) = min(cov_jhu_nordic(:));
        cov_stat(6,8) = max(cov_jhu_nordic(:));

        cov_stat(7,3) = median(cov_tract_online(:),'omitnan');
        cov_stat(7,4) = NaN;
        cov_stat(7,5) = median(cov_tract_offline(:),'omitnan');
        cov_stat(7,6) = NaN;
        cov_stat(7,7) = median(cov_tract_nordic(:),'omitnan');
        cov_stat(7,8) = NaN;
        
        cov_stat(8,3) = min(cov_tract_online(:));
        cov_stat(8,4) = max(cov_tract_online(:));
        cov_stat(8,5) = min(cov_tract_offline(:));
        cov_stat(8,6) = max(cov_tract_offline(:));
        cov_stat(8,7) = min(cov_tract_nordic(:));
        cov_stat(8,8) = max(cov_tract_nordic(:));

        corr_diff = corr_tract - corr_jhu;
        corr_jhu_online = corr_jhu(1:3:end-2,:);
        corr_jhu_offline = corr_jhu(2:3:end-1,:);
        corr_jhu_nordic = corr_jhu(3:3:end,:);
        corr_tract_online = corr_tract(1:3:end-2,:);
        corr_tract_offline = corr_tract(2:3:end-1,:);
        corr_tract_nordic = corr_tract(3:3:end,:);
        corr_diff_online = corr_tract_online - corr_jhu_online;
        corr_diff_offline = corr_tract_offline - corr_jhu_offline;
        corr_diff_nordic = corr_tract_nordic - corr_jhu_nordic;

        corr_stat(1,1) = mean(abs(corr_jhu(:)),'omitnan');
        corr_stat(1,2) = std(abs(corr_jhu(:)),'omitnan');
        corr_stat(2,1) = mean(abs(corr_tract(:)),'omitnan');
        corr_stat(2,2) = std(abs(corr_tract(:)),'omitnan');

        corr_stat(3,1) =mean(corr_diff(:),'omitnan');
        corr_stat(3,2) = std(corr_diff(:),'omitnan');
        [~, corr_stat(4,1)] = ttest(corr_jhu(:),corr_tract(:));
        corr_stat(4,2) = NaN;

        corr_stat(1,3) = mean(abs(corr_jhu_online(:)),'omitnan');
        corr_stat(1,4) = std(abs(corr_jhu_online(:)),'omitnan');
        corr_stat(1,5) = mean(abs(corr_jhu_offline(:)),'omitnan');
        corr_stat(1,6) = std(abs(corr_jhu_offline(:)),'omitnan');
        corr_stat(1,7) = mean(abs(corr_jhu_nordic(:)),'omitnan');
        corr_stat(1,8) = std(abs(corr_jhu_nordic(:)),'omitnan');

        corr_stat(2,3) = mean(abs(corr_tract_online(:)),'omitnan');
        corr_stat(2,4) = std(abs(corr_tract_online(:)),'omitnan');
        corr_stat(2,5) = mean(abs(corr_tract_offline(:)),'omitnan');
        corr_stat(2,6) = std(abs(corr_tract_offline(:)),'omitnan');
        corr_stat(2,7) = mean(abs(corr_tract_nordic(:)),'omitnan');
        corr_stat(2,8) = std(abs(corr_tract_nordic(:)),'omitnan');

        corr_stat(3,3) = mean(corr_diff_online(:),'omitnan');
        corr_stat(3,4) = std(corr_diff_online(:),'omitnan');
        corr_stat(3,5) = mean(corr_diff_offline(:),'omitnan');
        corr_stat(3,6) = std(corr_diff_offline(:),'omitnan');
        corr_stat(3,7) = mean(corr_diff_nordic(:),'omitnan');
        corr_stat(3,8) = std(corr_diff_nordic(:),'omitnan');

        [~, corr_stat(4,3)] = ttest(corr_jhu_online(:),corr_tract_online(:));
        corr_stat(4,4) = NaN;
        [~, corr_stat(4,5)] = ttest(corr_jhu_offline(:),corr_tract_offline(:));
        corr_stat(4,6) = NaN;
        [~, corr_stat(4,7)] = ttest(corr_jhu_nordic(:),corr_tract_nordic(:));
        corr_stat(4,8) = NaN;
        
        corr_stat(5,:) = estimate_corr_stat(r_mov_jhu);
        corr_stat(6,:) = estimate_corr_stat(r_mov_tract);
end

function p_ttest = plot_cat_scatter_loop(data,data_pos,ylbl_pos,y1,y2,ttle,ylbl,sbplymax,sbplymin,sbply,ylimits,modality,protocol_name,protocol_marker,pthr,fntsz,lnwdth,clr_grey)
        sbpl = 1;
        yy=1;
        for y = y1:y2
                for x = 1:size(ttle,2)
                        subplot(3,3,sbpl)
                        inp=squeeze(data(data_pos(y),x,:,:))';
                        if y == y1
                                ttle_text = ttle{1,x};
                        else
                                ttle_text = 'n/a';
                        end
                        if x == 1
                                ylbl_text = ylbl{ylbl_pos(y),1};
                        else
                                ylbl_text = 'n/a';
                        end
                        if sbpl >= 7
                                xlbl_text = protocol_name;
                        else
                                xlbl_text = ' ';
                        end
                        p_ttest(:,:,x,yy) = plot_cat_scatter(inp,protocol_marker,xlbl_text, ylbl_text,ttle_text,ylimits(sbpl,:),pthr,fntsz-1,lnwdth,clr_grey,modality);
                        ylm = ylim;
                        if sum(sbplymax==sbpl)==1
                                ylim([ylm(1) 1.01*ylm(2)])
                        elseif sum(sbplymin==sbpl)==1                  
                                ylim([0.94*ylm(1) ylm(2)])
                         elseif sum(sbply==sbpl)==1                  
                                ylim([0.94*ylm(1) 1.02*ylm(2)])
                        end
                        sbpl = sbpl + 1;
                end
                yy = yy + 1;
        end
end

function [marker_corr_age, marker_cov] = identify_biomarker(tbl_reduced,marker_name)
        tbl_reduced{2,1}='';tbl_reduced{10,1}='';tbl_reduced{18,1}='';
        online = cell2mat(tbl_reduced(contains(tbl_reduced(:,1),'-online'),strcmp(tbl_reduced(1,:),marker_name)));
        offline = cell2mat(tbl_reduced(contains(tbl_reduced(:,1),'-offline'),strcmp(tbl_reduced(1,:),marker_name)));
        nordic = cell2mat(tbl_reduced(contains(tbl_reduced(:,1),'-nordic'),strcmp(tbl_reduced(1,:),marker_name)));
        online = abs(online);
        offline = abs(offline);
        nordic = abs(nordic);
        marker_corr_age = [ mean(online) std(online) mean(offline) std(offline) mean(nordic) std(nordic) ];
        
        online = cell2mat(tbl_reduced(contains(tbl_reduced(:,1),'-online'),find(strcmp(tbl_reduced(1,:),marker_name)==1)+2));
        offline = cell2mat(tbl_reduced(contains(tbl_reduced(:,1),'-offline'),find(strcmp(tbl_reduced(1,:),marker_name)==1)+2));
        nordic = cell2mat(tbl_reduced(contains(tbl_reduced(:,1),'-nordic'),find(strcmp(tbl_reduced(1,:),marker_name)==1)+2));
        marker_cov = [ mean(online) std(online) mean(offline) std(offline) mean(nordic) std(nordic) ];       
end

function tbl = getsubvalue(sbid,roi,sub,protocol_name,mean_f1,mean_f2,mean_f3,...
    mean_d,mean_dispersion2,mean_dispersion3)
    tbl{1,1}=sub{sbid,1};
    tbl(1,2:5)=protocol_name;
    tbl{2,1} = [roi '-mean-f1'];
    tbl{3,1} = [roi '-mean-f2'];
    tbl{4,1} = [roi '-mean-f3'];
    tbl{5,1} = [roi '-mean-d'];
    tbl{6,1} = [roi '-mean-dispersion2'];
    tbl{7,1} = [roi '-mean-dispersion3'];
    tbl(2,2:5) = num2cell(mean_f1(sbid,:));
    tbl(3,2:5) = num2cell(mean_f2(sbid,:));
    tbl(4,2:5) = num2cell(mean_f3(sbid,:));
    tbl(5,2:5) = num2cell(mean_d(sbid,:));
    tbl(6,2:5) = num2cell(mean_dispersion2(sbid,:));
    tbl(7,2:5) = num2cell(mean_dispersion3(sbid,:));   
end