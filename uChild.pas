unit uChild;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.Menus;

type
  TfChild = class(TForm)
    PaintBox: TPaintBox;
    HScroll: TScrollBar;
    VScroll: TScrollBar;
    StatusBar: TStatusBar;
    panHScroll: TPanel;
    panGag: TPanel;
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure PaintBoxPaint(Sender: TObject);
    procedure FormMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure PaintBoxMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure PaintBoxMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure PaintBoxMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure HScrollScroll(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
    procedure VScrollScroll(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
  protected
    procedure WMSysCommand(var msg: TWMSysCommand); message WM_SysCommand;
    procedure MenuClick(Sender: TObject);
  private
    pan: TPoint;
    zoom: Integer;
    FBitmap: TBitmap;
    FMenu, FSubmenu: TMenuItem;

    function DoZoom(val: Integer): Integer; inline;
    function UnZoom(val: TRect): TRect; inline;
  public
    procedure Init(var bitmap: TBitmap; fname: string; menu: TMenuItem);
  end;

implementation

{$R *.dfm}

uses
  System.Math, System.StrUtils;

const
  MAX_SIZE: TPoint = (X: 800; Y: 600);
  ZOOM_STEP: Integer = 10;
  ZOOM_MAX: Integer = 1000;
  ZOOM_MIN: Integer = 20;

procedure TfChild.FormCreate(Sender: TObject);
begin
  DoubleBuffered := true;
  WinApi.Windows.SetStretchBltMode(PaintBox.Canvas.Handle, Winapi.Windows.HALFTONE);
  WinApi.Windows.SetBrushOrgEx(PaintBox.Canvas.Handle, 0, 0, nil);
  zoom := 100;
end;

/// <summary>
/// Takes ownership of bitmap argument
/// Registers subitem into a menu
/// </summary>
/// <param name="bitmap">Will transfer ownership</param>
/// <param name="menu">Will place a button there, can be nil</param>
procedure TfChild.Init(var bitmap: TBitmap; fname: string; menu: TMenuItem);
begin
  Caption := fname;

  FBitmap.Free();
  FBitmap := bitmap;
  bitmap := nil;

  if (menu <> nil) then begin
    FMenu := menu;

    FSubmenu := TMenuItem.Create(Self);
    FSubmenu.OnClick := MenuClick;
    FSubmenu.Caption := fname;

    FMenu.Add(FSubmenu);
  end;

  ClientHeight := System.Math.Min(FBitmap.Height, MAX_SIZE.Y);
  ClientWidth := System.Math.Min(FBitmap.Width, MAX_SIZE.X);

  PaintBox.Height := FBitmap.Height;
  PaintBox.Width := FBitmap.Width;
  PaintBox.Top := (ClientHeight - FBitmap.Height) div 2;
  PaintBox.Left := (ClientWidth - FBitmap.Width) div 2;

  FormResize(nil);
end;

procedure TfChild.MenuClick(Sender: TObject);
begin
  if (WindowState = TWindowState.wsMinimized)
  then WindowState := TWindowState.wsNormal;

  Self.BringToFront();
end;

procedure TfChild.FormResize(Sender: TObject);
  function ClampScrollChange(val: Integer): TScrollBarInc;
  begin
    result := System.Math.Min(System.Math.Max(val, System.Low(TScrollBarInc)), System.High(TScrollBarInc));
  end;

  /// <param name="wndsz">ClientSize of your container</param>
  /// <param name="lo">.Left / .Top of your content</param>
  /// <param name="sz">.Width / .Height of the content</param>
  procedure SetScrollBar(AScroll: TScrollBar; wndsz, lo, sz: Integer);
  begin
    var offset := System.Math.Min(lo, 0);
    var range := System.Math.Max(lo + sz, wndsz) - offset;
    if (range > wndsz) then try
      SendMessage(AScroll.Handle, WM_SETREDRAW, 0, 0); //get rid of flicker
      AScroll.PageSize := 0; //so we can safe set FMax
      AScroll.SetParams(-offset, 0, range); //now set FMax
      AScroll.PageSize := wndsz; //now pagesize can be set
      AScroll.LargeChange := ClampScrollChange((range - wndsz) div 3);
      AScroll.Tag := System.Math.Max(lo, 0);; //pb offset for current resize, used OnScroll
      AScroll.Visible := true;
    finally
      SendMessage(AScroll.Handle, WM_SETREDRAW, 1, 0);
      AScroll.Invalidate();
    end else begin
      AScroll.Visible := false;
    end;
  end;
begin
  SetScrollBar(VScroll, ClientHeight, PaintBox.Top, PaintBox.Height);
  SetScrollBar(HScroll, ClientWidth, PaintBox.Left, PaintBox.Width);
  panHScroll.Visible := HScroll.Visible;
end;

procedure TfChild.WMSysCommand(var msg: TWMSysCommand);
begin
  inherited;
  if (msg.CmdType = SC_MAXIMIZE) or (msg.CmdType = SC_RESTORE)
  then FormResize(nil);
end;

function TFChild.DoZoom(val: Integer): Integer;
begin
  result := System.Round(zoom * val / 100);
end;

function TFChild.UnZoom(val: TRect): TRect;
begin
  result.Top := System.Round(val.Top * 100 / zoom);
  result.Left := System.Round(val.Left * 100 / zoom);
  result.Right := System.Round(val.Right * 100 / zoom);
  result.Bottom := System.Round(val.Bottom * 100 / zoom);
end;

procedure TfChild.FormMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  Handled := true;
  var oldZoom := zoom;
  if (WheelDelta > 0) then begin
    if (zoom < ZOOM_MAX)
    then System.Inc(zoom, ZOOM_STEP)
    else Exit;
  end else begin
    if (zoom > ZOOM_MIN)
    then System.Dec(zoom, ZOOM_STEP)
    else Exit;
  end;

  MousePos := PaintBox.ScreenToClient(MousePos);
  var zkoeff: Double := (1 - zoom / oldZoom);
  PaintBox.Left := PaintBox.Left + System.Round(MousePos.X * zkoeff);
  PaintBox.Top := PaintBox.Top + System.Round(MousePos.Y * zkoeff);

  PaintBox.Height := DoZoom(FBitmap.Height);
  PaintBox.Width := DoZoom(FBitmap.Width);

  StatusBar.SimpleText := System.SysUtils.Format('Увеличение: %d%%', [zoom]);
  FormResize(nil);
end;

procedure TfChild.PaintBoxMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) then begin
    PaintBox.OnMouseMove := PaintBoxMouseMove;
    Self.OnMouseMove := PaintBoxMouseMove;
    PaintBox.OnMouseUp := PaintBoxMouseUp;
    Self.OnMouseUp := PaintBoxMouseUp;

    var mpos := Mouse.CursorPos;
    pan.X := mpos.X - PaintBox.Left;
    pan.Y := mpos.Y - PaintBox.Top;
  end;
end;

procedure TfChild.PaintBoxMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  var mpos := Mouse.CursorPos;
  PaintBox.Left := mpos.X - pan.X;
  PaintBox.Top := mpos.Y - pan.Y;
  FormResize(nil);
end;

procedure TfChild.PaintBoxMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  PaintBox.OnMouseMove := nil;
  Self.OnMouseMove := nil;
  PaintBox.OnMouseUp := nil;
  Self.OnMouseUp := nil;
end;

procedure TfChild.PaintBoxPaint(Sender: TObject);
begin
  var cRect := PaintBox.Canvas.ClipRect;
  var iRect := UnZoom(cRect);
  PaintBox.Canvas.CopyRect(cRect, FBitmap.Canvas, iRect);
end;

procedure TfChild.HScrollScroll(Sender: TObject; ScrollCode: TScrollCode;
  var ScrollPos: Integer);
begin
  ScrollPos := System.Math.Min(ScrollPos, HScroll.Max - HScroll.PageSize);
  PaintBox.Left := HScroll.Tag - ScrollPos;

  if (ScrollCode = TScrollCode.scEndScroll)
  then FormResize(Sender);
end;

procedure TfChild.VScrollScroll(Sender: TObject; ScrollCode: TScrollCode;
  var ScrollPos: Integer);
begin
  ScrollPos := System.Math.Min(ScrollPos, VScroll.Max - VScroll.PageSize);
  PaintBox.Top := VScroll.Tag - ScrollPos;

  if (ScrollCode = TScrollCode.scEndScroll)
  then FormResize(Sender);
end;

procedure TfChild.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := TCloseAction.caFree;
  FMenu.Remove(FSubmenu);
end;

procedure TfChild.FormDestroy(Sender: TObject);
begin
  FBitmap.Free();
end;

end.
