unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Menus, Vcl.ExtDlgs,

  Vcl.Imaging.pngimage, Vcl.Imaging.jpeg;

type
  TfMain = class(TForm)
    MainMenu: TMainMenu;
    miFile: TMenuItem;
    miFOpen: TMenuItem;
    OpenPictureDialog: TOpenPictureDialog;
    miWnd: TMenuItem;
    procedure FormShow(Sender: TObject);
    procedure miFOpenClick(Sender: TObject);
  protected
    procedure AfterShow(var msg: TMessage); message WM_USER;
  private
    procedure OpenImage(const fullname: string);
  public
    { Public declarations }
  end;

var
  fMain: TfMain;

implementation

{$R *.dfm}

uses uChild;

procedure TfMain.FormShow(Sender: TObject);
begin
  PostMessage(Handle, WM_USER, 0, 0);
end;

procedure TfMain.AfterShow(var msg: TMessage);
begin
  miFOpenClick(Self);
end;

type
  TImgClass = class of TGraphic;

///<summary>Loads image data into Bitmap parameter without taking ownership</summary>
///<param name="bitmap">Make sure it's free</param>
procedure ImageFromFile(const fullname: string; var bitmap: TBitmap; const imgClass: TImgClass);
begin
  var img: TGraphic := nil;

  try
    img := imgClass.Create();
    img.LoadFromFile(fullname);
    bitmap := TBitmap.Create();
    bitmap.PixelFormat := pf24bit;
    bitmap.Assign(img);
  finally
    img.Free();
  end;
end;

procedure TfMain.OpenImage(const fullname: string);
var bitmap: TBitmap;
begin
  bitmap := nil;
  try
    try
      var fext := LowerCase(ExtractFileExt(fullname));
      var fname := ExtractFileName(fullname);
      if (fext = '.bmp') then begin
        ImageFromFile(fullname, bitmap, TBitmap);
      end else if (fext = '.png') then begin
        ImageFromFile(fullname, bitmap, TPngImage);
      end else if (fext = '.jpg') or (fext = '.jpeg') then begin
        ImageFromFile(fullname, bitmap, TJPEGImage);
      end else begin
        ShowMessage(Format('Этот тип изображений [%s] не поддерживается'#13#10'%s', [fext, fullname]));
        Exit;
      end;

      var f := TfChild.Create(Self);
      f.Init(bitmap, fname, miWnd);
      f.Show();
    finally
      bitmap.Free();
    end;
  except on e: Exception do
    ShowMessage(Format('Не удалось открыть файл'#13#10'%s'#13#10#13#10'%s', [fullname, e.Message]));
  end;
end;

procedure TfMain.miFOpenClick(Sender: TObject);
begin
  if OpenPictureDialog.Execute(Self.Handle) then
    for var i := 0 to OpenPictureDialog.Files.Count - 1 do
      OpenImage(OpenPictureDialog.Files[i]);
end;

end.
