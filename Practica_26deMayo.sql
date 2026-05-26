/* ========================================
	Script: bd_universidad
	Motor: Microsoft SQL Server 2022
	Autor: María Celeste Carrasco Obando
	Fecha: Martes 26 de mayo del 2026
	======================================== */

-- ============ SECCIÓN DOWN (limpiar primero) ============
use master 
go

drop database if exists bd_universidad
go

-- ============ SECCIÓN UP (construir) ============

--Creacion de la base de datos
create database bd_universidad;
go
use bd_universidad;
go

--Creacion de tablas en orden de dependencias
create table Carrera(
id_carrera int identity (1,1),
nombre nvarchar (100) not null,
duracion_anios int not null,
modalidad nvarchar(50) not null,
constraint pk_carrera primary key (id_carrera)
)

create table Materia(
id_materia int identity (1,1),
codigo nvarchar(20) not null unique,
nombre nvarchar(100) not null,
creditos int not null,
semestre int not null,
constraint pk_materia primary key (id_materia)
)

create table Estudiante(
id_estudiante int identity (1,1),
carnet nvarchar(10) not null unique,
nombre_completo nvarchar(150) not null,
fecha_nacimiento date null,
email nvarchar(100) not null unique,
id_carrera int not null,
constraint pk_estudiante primary key (id_estudiante),
constraint fk_estudiante_carrera foreign key (id_carrera)
	references carrera (id_carrera)
)

create table Inscripcion(
id_inscripcion int identity (1,1),
id_estudiante int not null,
id_materia int not null,
anio int not null,
periodo nvarchar(20) not null,
nota_final decimal(5,2) null,
constraint pk_inscripcion primary key (id_inscripcion),
constraint fk_inscripcion_estudiante foreign key (id_estudiante)
	references estudiante (id_estudiante),
constraint fk_inscripcion_materia foreign key (id_materia)
	references materia (id_materia)
)

--Agregar columnas nuevas
alter table Estudiante 
	add telefono nvarchar(20) null
go

alter table Estudiante 
	add estado nvarchar(10) not null default N'Activo',
	constraint ck_estado_valido check (estado IN (N'Activo', N'Inactivo'))
go

alter table Materia
	add descripcion nvarchar(max) null
go

--Modificar y renombrar columnas
alter table Estudiante 
	alter column telefono nvarchar(25) null
go

exec sp_rename
	N'Carrera.duracion_anios',
	N'duracion',
	N'Column'
go

alter table Inscripcion
	alter column nota_final decimal(5,2) null
go

--Gestionar restricciones
alter table Carrera 
	add constraint ck_duracion_carrera check (duracion between 3 and 6)
go

create nonclustered index IX_estudiante_email
	on estudiante(email)
go

select name,definition
from sys.check_constraints 
where parent_object_id = object_id(N'Materia')
go

alter table Materia 
	drop constraint nombre_encontrado
go

alter table Materia 
	add constraint ck_semestre_valido check(semestre between 1 and 12)
go

--Eliminar columnas con alter
select d.name as default_name
from sys.default_constraints d
join sys.columns c on d.parent_column_id = c.column_id
	and d.parent_object_id = c.object_id
where c.object_id = object_id(N'Materia')
	and c.name = N'Descripcion'
go

alter table Materia 
	drop column descripcion
go

select column_name
from information_schema.columns
where table_name = 'Materia'
go

--Eliminar tablas respetando dependencias FK
drop table if exists Inscripcion
go

drop table if exists Estudiante
go

drop table if exists Materia
drop table if exists Carrera
go

--DROP vs TRUNCATE vs DELETE

--Recreación de estructuras bases
create table Carrera(
id_carrera int identity(1,1),
nombre nvarchar(100) not null,
duracion int not null,
modalidad nvarchar(50) not null,
constraint pk_carrera primary key (id_carrera),
constraint ck_duracion_carrera check (duracion between 3 and 6)
)

create table Materia(
id_materia int identity (1,1),
codigo nvarchar(20) not null,
nombre nvarchar(100) not null,
creditos int not null,
semestre int not null,
constraint pk_materia primary key (id_materia),
constraint uq_materia_codigo unique (codigo),
constraint ck_semestre_valido check (semestre between 1 and 12)
)

create table Estudiante(
id_estudiante int identity(1,1),
carnet nvarchar(20) not null,
nombre_completo nvarchar(150) not null,
fecha_nacimiento date not null,
id_carrera int not null,
telefono nvarchar(25) null,
estado nvarchar(10) not null default N'Activo',
constraint pk_estudiante primary key (id_estudiante),
constraint uq_estudiante_carnet unique (carnet),
constraint fk_estudiante_carrera foreign key (id_carrera)
	references Carrera (id_carrera),
constraint ck_estado_valido check (estado IN (N'Activo', N'Inactivo'))
)

create table Inscripcion(
id_inscripcion int identity(1,1),
id_estudiante int not null,
id_materia int not null,
anio int not null,
periodo nvarchar(20) not null,
nota_final decimal(5,2) null,
constraint pk_inscripcion primary key (id_inscripcion),
constraint fk_inscripcion_estudiante foreign key (id_estudiante)
	references Estudiante (id_estudiante),
constraint fk_inscripcion_materia foreign key (id_materia)
	references Materia (id_materia)
)

--Insercion de datos
insert into Carrera(nombre, duracion, modalidad) values
(N'Ingenieria de Sistemas', 5, N'Presencial'),
(N'Licenciatura en Economía', 4, N'Virtual'),
(N'Diseño Gráfico', 3, N'Semipresencial')

insert into Materia(codigo, nombre, creditos, semestre) values
('SIS-101', N'Introducción a la programacion', 4, 1),
('MAT-202', N'Cálculo I', 5, 2),
('ECO-110', N'Microeconomía I', 3, 1);

--Truncate
select * from Carrera
begin transaction
--Vaciamos la tabla usando TRUNCATE
truncate table Carrera

--Se elimina la restriccion de la llave foranea para poder ejecutar truncate
alter table Estudiante 
    drop constraint fk_estudiante_carrera;
go
--Desacemos la operacion
rollback transaction
--Se vuelve a crear la restriccion para mantener la integridad
alter table Estudiante 
    add constraint fk_estudiante_carrera foreign key (id_carrera) 
    references Carrera(id_carrera);
go

--Insercion de datos en la tabla Materia
insert into Materia(codigo, nombre, creditos, semestre) values
('TEST-1', 'Materia Prueba 1', 3, 1),
('TEST-2', 'Materia Prueba 2', 3, 1),
('TEST-3', 'Materia Prueba 3', 3, 1)

--Eliminarlos usando delete
delete from Materia where codigo like 'TEST-%'
--Insertar un nuevo registro 
insert into Materia (codigo, nombre, creditos, semestre) values
('NUEVA-1', 'Materia Posterior a Delete', 4, 2);
--Verificar resultado
select * from Materia

--Comportamiento de identity con truncate
--Eliminamos la restriccion de la llave foranea 
alter table Inscripcion
	drop constraint fk_inscripcion_materia
go
-- Vaciamos por completo la tabla MATERIA mediante TRUNCATE
truncate table Materia

-- Insertamos un nuevo registro desde cero
insert into MATERIA (codigo, nombre, creditos, semestre) values 
('REINICIO-1', 'Materia Posterior a Truncate', 4, 1)

-- Verificar el ID asignado
select * from Materia