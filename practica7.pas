{ ================== CONFIGURACIÓN DEL COMPILADOR ================== }

{$mode objfpc}
{$H+}
{$R+}
{$Q+}
{$V+}
{$D+}
{$warnings on}
{$T+}
{$X-}

{ ================================================================ }

program practica7;
uses cwstring;

const
    NumNotas = 5;
    NifMax = 1000;

type
    TipoEntrada = (Extraordinaria, Ordinaria, FIN);
    TipoMatricula = Extraordinaria..Ordinaria;
    TipoCurso = integer;
    TipoGrupo = char;
    TipoNumeroNif = 1..NifMax;

    TipoNif = record
        numero: TipoNumeroNif;
        letra: char;
    end;

    TipoAsignatura = (Matematicas, Fisica, Geografia);
    TipoNumNota = real;

    TipoNotas = record
        asignatura: TipoAsignatura;
        numero: TipoNumNota;
    end;

    TipoAlumno = record
        entrada: TipoEntrada;
        matricula: TipoMatricula;
        curso: TipoCurso;
        grupo: TipoGrupo;
        nif: TipoNIF;
        nota: array[1..NumNotas] of TipoNotas;
    end;

{ ================== NUEVO: INSTRUCCIONES ================== }
{ Se añaden para que el usuario use números en lugar de texto,
  evitando problemas con acentos y errores de escritura }
procedure instrucciones;
begin
  writeln('===== INSTRUCCIONES =====');
  writeln('Introduce los datos usando numeros:');
  writeln('Entrada / Matricula:');
  writeln('  1 - Extraordinaria');
  writeln('  2 - Ordinaria');
  writeln('  0 - FIN (solo en entrada)');
  writeln;
  writeln('Asignaturas:');
  writeln('  1 - Matematicas');
  writeln('  2 - Fisica');
  writeln('  3 - Geografia');
  writeln('=========================');
  writeln;
end;

{ ================== NUEVO: FUNCION PARA MOSTRAR ENUM ================== }
{ Convierte la asignatura (enum) a texto legible }
function asignaturaToStr(a: TipoAsignatura): string;
begin
  case a of
    Matematicas: asignaturaToStr := 'Matematicas';
    Fisica: asignaturaToStr := 'Fisica';
    Geografia: asignaturaToStr := 'Geografia';
  end;
end;

procedure leeralumno(var a: TipoAlumno; var ok: boolean);
var
  opcion: integer; { MODIFICACIÓN: usamos enteros en lugar de strings }
  i: integer;
begin
  writeln('Introduce el tipo de entrada:');
  readln(opcion);

  { MODIFICACIÓN: uso de menú numérico en lugar de texto }
  case opcion of
    1: a.entrada := Extraordinaria;
    2: a.entrada := Ordinaria;
    0: a.entrada := FIN;
  else
    writeln('Opcion no valida.');
    ok := false;
    exit;
  end;

  ok := a.entrada <> FIN;

  if ok then
  begin
    { MODIFICACIÓN: lectura de matrícula mediante número }
    writeln('Introduce matricula:');
    readln(opcion);

    case opcion of
      1: a.matricula := Extraordinaria;
      2: a.matricula := Ordinaria;
    else
      writeln('Opcion no valida. Se asigna Ordinaria.');
      a.matricula := Ordinaria;
    end;

    writeln('Introduce curso (numero entero):');
    readln(a.curso);

    writeln('Introduce grupo (una letra):');
    readln(a.grupo);

    writeln('Introduce NIF numero menor que 1000:');
    readln(a.nif.numero);

    writeln('Introduce NIF letra:');
    readln(a.nif.letra);

    for i := 1 to NumNotas do
    begin
      writeln('Introduce asignatura ', i, ':');
      readln(opcion);

      { MODIFICACIÓN: asignaturas por número en lugar de texto }
      case opcion of
        1: a.nota[i].asignatura := Matematicas;
        2: a.nota[i].asignatura := Fisica;
        3: a.nota[i].asignatura := Geografia;
      else
        writeln('Opcion no valida. Se asigna Matematicas.');
        a.nota[i].asignatura := Matematicas;
      end;

      writeln('Introduce la nota de la asignatura ', i, ':');
      readln(a.nota[i].numero);
    end;
  end;
end;

function sumarnotas(a: TipoAlumno): real;
var
    i: integer;
begin
    sumarnotas := 0.0;
    for i := 1 to NumNotas do
        sumarnotas := sumarnotas + a.nota[i].numero;
end;

function medianotas(a: TipoAlumno): real;
begin
    medianotas := sumarnotas(a) / NumNotas;
end;

procedure ordenarnotas(var a: TipoAlumno);
var
    i, j: integer;
    nota: TipoNotas;
begin
    for i := 1 to NumNotas - 1 do
        for j := 1 to NumNotas - i do
            if a.nota[j].numero < a.nota[j + 1].numero then
            begin
                nota := a.nota[j];
                a.nota[j] := a.nota[j + 1];
                a.nota[j + 1] := nota;
            end;
end;

function mediaalumnos(mt: real; na: integer): real;
begin
    mediaalumnos := mt / na;
end;

procedure escribirnotas(a: TipoAlumno; mt: real; na: integer);
var
    i: integer;
    copia: TipoAlumno;
begin
    { MODIFICACIÓN: copia para no alterar el original }
    copia := a;
    ordenarnotas(copia);

    { MODIFICACIÓN: evitar división por cero }
    if na > 0 then
        writeln('Media total: ', mediaalumnos(mt, na):0:2)
    else
    begin
        writeln('No hay alumnos.');
        exit;
    end;

    writeln('Mejor: ', medianotas(a):0:2);
    writeln('Mejor alumno:');
    write('NIF ', a.nif.numero, ' ');
    write(a.nif.letra, ' Curso ');
    writeln(a.curso, ' ', a.grupo);

    writeln('Matricula ', a.matricula);

    for i := 1 to NumNotas do
    begin
        { MODIFICACIÓN: usamos función para mostrar texto en lugar del enum }
        write(asignaturaToStr(copia.nota[i].asignatura), ' ');
        writeln(copia.nota[i].numero:0:2);
    end;
end;

var
    a: TipoAlumno;
    ok: boolean;
    best: TipoAlumno;
    numalumnos: integer;
    mediatotal: real;

begin
    { MODIFICACIÓN: mostramos instrucciones al inicio }
    instrucciones;

    numalumnos := 0;
    mediatotal := 0.0;

    leeralumno(a, ok);

    { MODIFICACIÓN: inicialización segura }
    if ok then
        best := a;

    while ok do
    begin
        mediatotal := mediatotal + medianotas(a);
        numalumnos := numalumnos + 1;

        { MODIFICACIÓN: comparación antes de leer siguiente }
        if medianotas(a) >= medianotas(best) then
            best := a;

        leeralumno(a, ok);
    end;

    escribirnotas(best, mediatotal, numalumnos);
end.
