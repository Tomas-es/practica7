{ ================== CONFIGURACIÓN DEL COMPILADOR ================== }
{ Se activan opciones de seguridad, depuración y control de errores }

{$mode objfpc}   // Modo moderno de Object Pascal
{$H+}            // Strings tipo AnsiString (dinámicos)
{$R+}            // Comprobación de rangos
{$Q+}            // Comprobación de overflow
{$V+}            // Verificación de parámetros tipo var
{$D+}            // Información de depuración
{$warnings on}   // Activar advertencias
{$T+}            // Punteros tipados
{$X-}            // Sintaxis extendida desactivada

{ ================================================================ }

program practica7;

{ Permite mejor manejo de caracteres en sistemas Unix (UTF-8) }
uses cwstring;

const
    NumNotas = 5;     // Número de notas por alumno
    NifMax = 1000;   // Límite del número de NIF (simplificado)

type
    { Tipo de entrada de datos }
    TipoEntrada = (Extraordinaria, Ordinaria, FIN);

    { Matrícula solo puede ser Extraordinaria u Ordinaria (no FIN) }
    TipoMatricula = Extraordinaria..Ordinaria;

    TipoCurso = integer;
    TipoGrupo = char;

    { NIF simplificado }
    TipoNumeroNif = 1..NifMax;

    TipoNif = record
        numero: TipoNumeroNif;
        letra: char;
    end;

    { Asignaturas disponibles }
    TipoAsignatura = (Matematicas, Fisica, Geografia);

    TipoNumNota = real;

    { Nota de una asignatura }
    TipoNotas = record
        asignatura: TipoAsignatura;
        numero: TipoNumNota;
    end;

    { Estructura completa de un alumno }
    TipoAlumno = record
        entrada: TipoEntrada;
        matricula: TipoMatricula;
        curso: TipoCurso;
        grupo: TipoGrupo;
        nif: TipoNIF;
        nota: array[1..NumNotas] of TipoNotas;
    end;

{ ================== INSTRUCCIONES ================== }
{ Muestra al usuario cómo introducir los datos correctamente }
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

{ ================== CONVERSIÓN ENUM A TEXTO ================== }
{ Permite mostrar por pantalla una asignatura en formato legible }
function asignaturaToStr(a: TipoAsignatura): string;
begin
  case a of
    Matematicas: asignaturaToStr := 'Matematicas';
    Fisica: asignaturaToStr := 'Fisica';
    Geografia: asignaturaToStr := 'Geografia';
  end;
end;

{ ================== LECTURA DE UN ALUMNO ================== }
{ Lee todos los datos de un alumno desde teclado }
{ ok indica si se debe continuar o finalizar (FIN) }
procedure leeralumno(var a: TipoAlumno; var ok: boolean);
var
  opcion: integer;  // Variable auxiliar para menús numéricos
  i: integer;
begin
  writeln('Introduce el tipo de entrada:');
  readln(opcion);

  { Traducción de número a enumerado }
  case opcion of
    1: a.entrada := Extraordinaria;
    2: a.entrada := Ordinaria;
    0: a.entrada := FIN;
  else
    writeln('Opcion no valida.');
    ok := false;
    exit;
  end;

  { Si se introduce FIN, se termina la entrada de datos }
  ok := a.entrada <> FIN;

  if ok then
  begin
    { Lectura de matrícula mediante menú }
    writeln('Introduce matricula:');
    readln(opcion);

    case opcion of
      1: a.matricula := Extraordinaria;
      2: a.matricula := Ordinaria;
    else
      writeln('Opcion no valida. Se asigna Ordinaria.');
      a.matricula := Ordinaria;
    end;

    { Resto de datos básicos }
    writeln('Introduce curso (numero entero):');
    readln(a.curso);

    writeln('Introduce grupo (una letra):');
    readln(a.grupo);

    writeln('Introduce NIF numero menor que 1000:');
    readln(a.nif.numero);

    writeln('Introduce NIF letra:');
    readln(a.nif.letra);

    { Lectura de las notas }
    for i := 1 to NumNotas do
    begin
      writeln('Introduce asignatura ', i, ':');
      readln(opcion);

      { Traducción número -> asignatura }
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

{ ================== SUMA DE NOTAS ================== }
{ Devuelve la suma total de las notas de un alumno }
function sumarnotas(a: TipoAlumno): real;
var
    i: integer;
begin
    sumarnotas := 0.0;
    for i := 1 to NumNotas do
        sumarnotas := sumarnotas + a.nota[i].numero;
end;

{ ================== MEDIA DE UN ALUMNO ================== }
function medianotas(a: TipoAlumno): real;
begin
    medianotas := sumarnotas(a) / NumNotas;
end;

{ ================== ORDENAR NOTAS ================== }
{ Ordena las notas de mayor a menor (método burbuja) }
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

{ ================== MEDIA GLOBAL ================== }
{ Calcula la media de todos los alumnos }
function mediaalumnos(mt: real; na: integer): real;
begin
    mediaalumnos := mt / na;
end;

{ ================== ESCRITURA DE RESULTADOS ================== }
{ Muestra la información del mejor alumno y estadísticas }
procedure escribirnotas(a: TipoAlumno; mt: real; na: integer);
var
    i: integer;
    copia: TipoAlumno;
begin
    { Se usa copia para no modificar el alumno original al ordenar }
    copia := a;
    ordenarnotas(copia);

    { Evitar división por cero }
    if na > 0 then
        writeln('Media total: ', mediaalumnos(mt, na):0:2)
    else
    begin
        writeln('No hay alumnos.');
        exit;
    end;

    writeln('Mejor: ', medianotas(a):0:2);
    writeln('Mejor alumno:');

    { Datos identificativos }
    write('NIF ', a.nif.numero, ' ');
    write(a.nif.letra, ' Curso ');
    writeln(a.curso, ' ', a.grupo);

    writeln('Matricula ', a.matricula);

    { Mostrar notas ordenadas }
    for i := 1 to NumNotas do
    begin
        write(asignaturaToStr(copia.nota[i].asignatura), ' ');
        writeln(copia.nota[i].numero:0:2);
    end;
end;

{ ================== PROGRAMA PRINCIPAL ================== }
var
    a: TipoAlumno;      // Alumno actual
    ok: boolean;        // Control de fin de entrada
    best: TipoAlumno;   // Mejor alumno
    numalumnos: integer;
    mediatotal: real;

begin
    instrucciones;  // Mostrar instrucciones al usuario

    numalumnos := 0;
    mediatotal := 0.0;

    leeralumno(a, ok);

    { Inicialización segura del mejor alumno }
    if ok then
        best := a;

    { Bucle principal de lectura }
    while ok do
    begin
        mediatotal := mediatotal + medianotas(a);
        numalumnos := numalumnos + 1;

        { Actualizar mejor alumno }
        if medianotas(a) >= medianotas(best) then
            best := a;

        leeralumno(a, ok);
    end;

    { Mostrar resultados finales }
    escribirnotas(best, mediatotal, numalumnos);
end.
