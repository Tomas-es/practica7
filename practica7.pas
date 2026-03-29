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

procedure leeralumno(var a: TipoAlumno; var ok: boolean);
var
  s: string;
  i: integer;
begin
  writeln('Introduce el tipo de entrada (Extraordinaria, Ordinaria o FIN):');
  readln(s);

  if s = 'Extraordinaria' then
    a.entrada := Extraordinaria
  else if s = 'Ordinaria' then
    a.entrada := Ordinaria
  else if s = 'FIN' then
    a.entrada := FIN
  else
  begin
    writeln('Entrada no válida.');
    ok := false;
    exit;
  end;

  ok := a.entrada <> FIN;

  if ok then
  begin
    { MODIFICACIÓN: ahora sí leemos la matrícula en lugar de asignarla automáticamente }
    writeln('Introduce matrícula (Extraordinaria u Ordinaria):');
    readln(s);
    if s = 'Extraordinaria' then
      a.matricula := Extraordinaria
    else
      a.matricula := Ordinaria;

    writeln('Introduce curso (número entero):');
    readln(a.curso);

    writeln('Introduce grupo (una letra):');
    readln(a.grupo);

    writeln('Introduce NIF número menor que 1000 en esta practica:');
    readln(a.nif.numero);

    writeln('Introduce NIF letra:');
    readln(a.nif.letra);

    for i := 1 to NumNotas do
    begin
      writeln('Introduce asignatura ', i, ' (Matematicas, Fisica, Geografia):');
      readln(s);

      if s = 'Matematicas' then
        a.nota[i].asignatura := Matematicas
      else if s = 'Fisica' then
        a.nota[i].asignatura := Fisica
      else if s = 'Geografia' then
        a.nota[i].asignatura := Geografia
      else
      begin
        writeln('Asignatura no válida. Se asigna Matematicas por defecto.');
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
    { MODIFICACIÓN: trabajamos con una copia para no alterar el orden original }
    copia := a;
    ordenarnotas(copia);

    { MODIFICACIÓN: control de división por cero }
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
        write(copia.nota[i].asignatura, ' ');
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
    numalumnos := 0;
    mediatotal := 0.0;

    leeralumno(a, ok);

    { MODIFICACIÓN: solo inicializamos best si el primer alumno es válido }
    if ok then
        best := a;

    while ok do
    begin
        mediatotal := mediatotal + medianotas(a);
        numalumnos := numalumnos + 1;

        { MODIFICACIÓN: comparación ANTES de leer el siguiente alumno
          para evitar usar datos inválidos o FIN }
        if medianotas(a) >= medianotas(best) then
            best := a;

        leeralumno(a, ok);
    end;

    escribirnotas(best, mediatotal, numalumnos);
end.
