program RegulaTest;

uses
  VCL.Forms,
  uMain in 'uMain.pas' {fMain},
  uChild in 'uChild.pas' {fChild};

{$R *.res}

begin
  Application.Initialize;
  Application.Title := 'Regula - Test App';
  Application.CreateForm(TfMain, fMain);
  Application.Run;
end.
