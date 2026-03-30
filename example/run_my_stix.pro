PRO run_my_stix

  ; 告诉STIX工具包：校准文件就在这个文件夹里
  setenv, 'STX_DET=E:\IDL_ENVI\IDL85\lib\STIX-GSW-master\stix\dbase\detector'   ; ELUT校准文件
  setenv, 'SSW_STIX=E:\IDL_ENVI\IDL85\lib\STIX-GSW-master\stix\dbase\detector'
  setenv, 'STX_GRID=E:\IDL_ENVI\IDL85\lib\STIX-GSW-master\stix\dbase\grid'
  setenv, 'OUT=E:\sunpython\IDL_process'
  setenv, 'SSW=D:\ssw'
  
  ; 设置库路径（如果未在启动文件中配置，则在此临时添加）
  !PATH = 'E:\IDL_ENVI\IDL85\lib\astron\pro\fits' + ';' + !PATH
  !PATH = 'E:\IDL_ENVI\IDL85\lib\STIX-GSW-master\stix\idl\io' + ';' + !PATH
  !PATH = 'E:\IDL_ENVI\IDL85\lib\ssw' + ';' + !PATH
  !PATH = 'E:\IDL_ENVI\IDL85\lib\STIX-GSW-master\stix\idl\processing\spectrogram\' + ';' + !PATH
  !PATH = 'E:\IDL_ENVI\IDL85\lib\SolarSoft\gen\idl\spectra' + ';' + !PATH
  !PATH = 'E:\IDL_ENVI\IDL85\lib\STIX-GSW-master\stix\idl\processing\drm\' + ';' + !PATH
  !PATH = 'E:\IDL_ENVI\IDL85\lib\STIX-GSW-master\stix\idl\processing\livetime' + ';' + !PATH
  !PATH = 'E:\IDL_ENVI\IDL85\lib\STIX-GSW-master\stix\idl\structures' + ';' + !PATH
  !PATH = 'D:\ssw\gen\idl\fits' + ';' + !PATH
  !PATH = 'D:\ssw\packages\spex\idl\object_spex' + ';' + !PATH
  !PATH = 'D:\ssw\gen\idl\widgets' + ';' + !PATH
  !PATH = 'D:\ssw\hessi\idl\gen' + ';' + !PATH
  
  ; 输入文件（请修改为您的实际文件路径）
  science_file = 'E:\sunpython\IDL_process\solo_L1_stix-sci-xray-cpd_20240514T163846-20240514T171415_V02_2405147703-49189.fits'
  
  ; 可选背景文件（如果没有则留空字符串）
  background_file = ''   ; 例如 'E:\...\background.fits'
  !null = mrdfits(science_file, 0, primary_header)
  ;读取头信息，获取距离和时间偏移校正（可选，但建议做）
  ;该过程读取 STIX 科学数据 FITS 文件主头中的星历数据，并返回光谱学所需的参数。
  ;请注意，这些参数是针对太阳中心和文件的平均时间，因此可能并不适用于所有用途
  stx_get_header_corrections, science_file, distance=distance, time_shift=time_shift

  ; 根据文件名判断数据类型，并调用对应的转换函数
  ; 文件名包含 'cpd' 或 'xray-l1' 时，应使用 stx_convert_pixel_data
  ; 文件名包含 'spec' 或 'spectrogram' 时，应使用 stx_convert_spectrogram
  ; 您的文件名包含 'cpd'，所以使用 stx_convert_pixel_data
  ;-------------------------------------------------------------------------------------
  ;该过程读取 STIX 科学数据 X 射线压缩 1 级（压缩像素数据文件），并将其转换为 OSPEX 可读取的光谱图文件。
  ;该光谱图以能量和时间数组的形式表示，因此会对单个像素和探测器计数进行求和。同时生成相应的探测器响应矩阵文件。
  ;如果提供了背景文件，则将其减去。还会应用多项修正，例如光行差时间等。
  stx_convert_pixel_data, $
    specfile = 'E:\sunpython\IDL_process\my_spectrum.fits', $
    srmfile  = 'E:\sunpython\IDL_process\my_srm.fits', $
    fits_path_data = science_file, $
    fits_path_bk = background_file, $
    distance = distance, $
    time_shift = time_shift, $
    plot = 1
    ;可选参数：打印提示信息、elut校正
    ;silent = 1
    ;elut_correction = 0
    
  print, '转换完成！生成的文件位于当前目录。' + GETENV('OUT')
END