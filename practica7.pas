{ ================== CONFIGURACIÓN DEL COMPILADOR ================== }

{$mode objfpc}   // Modo Object Pascal moderno
{$H+}            // Usa AnsiString
{$R+}            // Range checking
{$Q+}            // Overflow checking
{$V+}            // Verificación de strings tipo var
{$D+}            // Información de depuración
{$warnings on}   // Activar advertencias
{$T+}            // Punteros tipados
{$X-}            // Sintaxis extendida desactivada

{ ================================================================ }

program practica7;
// Por cofirmar la compatibilidad con UTF8
uses cwstring;
const
    NumNotas = 5;
    NifMax = 1000;

type
    TipoEntrada = (Extraordinaria, Ordinaria, FIN);
    // Solo el rango es válido excluyendo FIN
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

// Ojo, paso por referencia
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
    // Cuidado con los acentos
    writeln('Introduce matrícula (Extraordinaria u Ordinaria):');
    a.matricula := a.entrada;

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
      writeln('Introduce asignatura ', i, ' (Matemáticas, Física, Geografía):');
      readln(s);
      if s = 'Matemáticas' then
        a.nota[i].asignatura := Matematicas
      else if s = 'Física' then
        a.nota[i].asignatura := Fisica
      else if s = 'Geografía' then
        a.nota[i].asignatura := Geografia
      else
      begin
        writeln('Asignatura no válida. Se asigna Matemáticas por defecto.');
        a.nota[i].asignatura := Matematicas;
      end;

      writeln('Introduce la nota de la asignatura ', i, ':');
      readln(a.nota[i].numero);
    end;
  end;
end;

function sumarnotas(a: TipoAlumno): real;
var
    suma: real;
    i: integer;
begin
    suma := 0.0;
    for i := 1 to NumNotas do
    begin
        suma := suma + a.nota[i].numero;
    end;
    result := suma;
end;

function medianotas(a: TipoAlumno): real;
begin
    result := sumarnotas(a) / NumNotas;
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
begin
    ordenarnotas(a);
    writeln('Media total: ', mediaalumnos(mt, na):0:2);
    writeln('Mejor: ', medianotas(a):0:2);
    writeln('Mejor alumno:');
    write('NIF ', a.nif.numero, ' ');
    write(a.nif.letra, ' ', 'Curso ');
    writeln(a.curso, ' ', a.grupo);
    writeln('Matricula ', a.matricula);
    for i := 1 to NumNotas do
    begin
        write(a.nota[i].asignatura, ' ');
        writeln(a.nota[i].numero:0:2);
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
    best := a;

    while ok do
    begin
        mediatotal := mediatotal + medianotas(a);
        numalumnos := numalumnos + 1;
        leeralumno(a, ok);
        if medianotas(a) >= medianotas(best) then
        begin
            best := a;
        end;
    end;

    escribirnotas(best, mediatotal, numalumnos);
end.
