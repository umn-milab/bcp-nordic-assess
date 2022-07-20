function bcp_snr_dmri(file_in,file_out,kc,n)
    disp('dMRI noise variance estimation has started.')
    data = niftiread(file_in);
    info = niftiinfo(file_in);

%     kc=27.5;
%     n=3;

    data_xmax=size(data,1);
    data_ymax=size(data,2);

    if mod(data_xmax,2)==0
        xmax = data_xmax + 1;
    else
        xmax = data_xmax;
    end

    if mod(data_ymax,2)==0
        ymax = data_ymax + 1;
    else
        ymax = data_ymax;
    end

    x = -floor(xmax/2):floor(xmax/2);
    y = -floor(ymax/2):floor(ymax/2);

    kx = x*2*pi/xmax;
    ky = y*2*pi/ymax;

    for idx = 1:length(x)
        for idy = 1:length(y)
            F(idx,idy) = 1/sqrt(1+(kc^2/(kx(idx)^2+ky(idy)^2))^n);
        end
    end

    F0=mean(F(:));
    F = F/F0;
    F = ifftshift(F);

    noise = zeros(size(data));
    for vol = 1:size(data,4)
        for z = 1:size(data,3)
            im = squeeze(data(:,:,z,vol));
            if xmax>data_xmax
                im(end+1,:) = 0;
            end
            if ymax>data_ymax
                im(:,end+1) = 0;
            end
            im_filt = real(ifft2(fft2(im).*F));
            if xmax>data_xmax
                im_filt(end,:) = [];
            end
            if ymax>data_ymax
                im_filt(:,end) = [];
            end
            noise(:,:,z,vol) = im_filt;
        end
    end
    noise = single(noise);
    niftiwrite(noise, file_out, info)
    disp('dMRI noise variance estimation is done.')
end
