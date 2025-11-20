object fMain: TfMain
  Left = 0
  Top = 0
  Width = 1024
  Height = 768
  AutoScroll = True
  Caption = 'Regula - Test App'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  FormStyle = fsMDIForm
  Menu = MainMenu
  OnShow = FormShow
  TextHeight = 15
  object MainMenu: TMainMenu
    Left = 32
    Top = 384
    object miFile: TMenuItem
      Caption = #1060#1072#1081#1083
      object miFOpen: TMenuItem
        Caption = #1054#1090#1082#1088#1099#1090#1100
        ShortCut = 16463
        OnClick = miFOpenClick
      end
    end
    object miWnd: TMenuItem
      Caption = #1054#1082#1085#1086
    end
  end
  object OpenPictureDialog: TOpenPictureDialog
    DefaultExt = '*.jpg'
    Filter = 
      'Supported images (*.jpg;*.jpeg;*.png;*.bmp)|*.jpg;*.jpeg;*.png;*' +
      '.bmp|JPEG Image File (*.jpg;*.jpeg)|*.jpg;*.jpeg|Portable Networ' +
      'k Graphics (*.png)|*.png|Bitmaps (*.bmp)|*.bmp'
    Options = [ofAllowMultiSelect, ofPathMustExist, ofFileMustExist, ofEnableSizing]
    Title = #1054#1090#1082#1088#1099#1090#1100' '#1080#1079#1086#1073#1088#1072#1078#1077#1085#1080#1077'...'
    Left = 32
    Top = 440
  end
end
