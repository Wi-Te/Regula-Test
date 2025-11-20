object fChild: TfChild
  Left = 0
  Top = 0
  Caption = 'fChild'
  ClientHeight = 441
  ClientWidth = 624
  Color = clBtnFace
  Constraints.MinHeight = 180
  Constraints.MinWidth = 320
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  FormStyle = fsMDIChild
  Visible = True
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnMouseDown = PaintBoxMouseDown
  OnMouseWheel = FormMouseWheel
  OnResize = FormResize
  TextHeight = 15
  object PaintBox: TPaintBox
    Left = 0
    Top = 0
    Width = 300
    Height = 300
    OnMouseDown = PaintBoxMouseDown
    OnPaint = PaintBoxPaint
  end
  object VScroll: TScrollBar
    Left = 607
    Top = 0
    Width = 17
    Height = 405
    Align = alRight
    Kind = sbVertical
    LargeChange = 30
    PageSize = 30
    TabOrder = 0
    OnScroll = VScrollScroll
    ExplicitLeft = 519
    ExplicitTop = 8
  end
  object StatusBar: TStatusBar
    Left = 0
    Top = 422
    Width = 624
    Height = 19
    Panels = <>
    SimplePanel = True
    SimpleText = 'Zoom: 100%'
  end
  object panHScroll: TPanel
    Left = 0
    Top = 405
    Width = 624
    Height = 17
    Align = alBottom
    BevelOuter = bvNone
    ParentBackground = False
    TabOrder = 2
    ExplicitLeft = 184
    ExplicitTop = 240
    ExplicitWidth = 281
    object HScroll: TScrollBar
      Left = 0
      Top = 0
      Width = 605
      Height = 17
      Align = alClient
      LargeChange = 30
      PageSize = 30
      TabOrder = 0
      OnScroll = HScrollScroll
      ExplicitWidth = 513
    end
    object panGag: TPanel
      Left = 605
      Top = 0
      Width = 19
      Height = 17
      Align = alRight
      BevelOuter = bvNone
      ParentBackground = False
      TabOrder = 1
      ExplicitLeft = 607
    end
  end
end
