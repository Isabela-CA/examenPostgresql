-- ejercicio 
/*
 * crear una vista que muestre la informacion basica de todos los paises
 * europeos, incluyendo el nombre, capital y esperanza de vida
 * 
 */
create view vistas_ paises_europeos as
select p.name, as nombre_pais, 
p.population as poblacion,
p.lifeexpectancy as esperanza_vida
from country p
left join city c on p.capital = c.id
where p.continent = 'Europe';

select * from vistas_paises_europeos;

/*
 *crear una vista que calcule la densidad de poblacion (hab * km2)
 *para todos los paises y los ordene de mayor a menor densidad 
 */

create view densidad_paises as
select name as pais,
population as poblacion, 
surfacearea as superficie,
population / surfacearea as densidad_poblacion
from country c 
where population > 0
order by densidad_poblacion desc ;

select * from densidad_paises;


-- FUNCIONES
-- sintaxis 
/*
 * create function nombre_funcion (param1 tipo, param2, tipo, ....)
 * return tipo_retorno as 
 * $$
 * begin 
 * 		-- ligica del funcion
 * 		RETURN valor 
 * end;
 * $$ language plsql;
 */

/*
 * ejemplo 1
 * crear una funcion que calcule y devuelva la densidad de poblacion 
 * de un pais, si se le pasa el codigo del pais
 */
 
create function calcular_den_pobl_pais(codigo_pais char(3))
returns decimal as
$$ 
declare 
	densidad decimal;
begin
	select population / nullif(surfacearea, 0) into densidad
	from country 
	where code = codigo_pais;

	return densidad;
end;
$$ language plpgsql;



/*
 * ejrcicio 
 * crea una funcion que devuelva las n ciudades mas pobladas de un pais
 * determinado
 * NOTA: se devuelve n ciudade, o sea una tabla
 */

create function ciudades_mas_pobladas_pais(cod_pais char(3), cantidad integer)
returns table (
	id bigint,
	nombre char(35),
	poblacion int4
) as 
$$ 
begin 
	return query
	select c.id, c.name, c.population
	from city c
	where c.countrycode = cod_pais
	order by population desc 
	limit cantidad;
end;
$$ language plpgsql;

select * from ciudades_mas_pobladas_pais('COL', 5);


-- PROCEDIMIENTO

/*
 *CREAR un procedimiento que alcualice la poblacion de un pais por el nuevo valor
 *ingresado 
 */

create or replace procedure actualizar_pob_pais (cod_pais char(3), new_pob int4)
language plpgsql
as $$
begin 
	update country 
	set population = new_pob
	where code = cod_pais;

	if not found then 
		raise notice 'No se encontro el pais con codigo: %', cod_pais;
	else
		raise notice 'poblacion actualizada para el pais %', cod_pais;
	end if;
end;
$$;
 
call actualizar_pob_pais('BGR', 20000000);


-- Triggers 
-- 1. funcion de trigger
-- 2. asociar la funcion a una tabla
-- Sintaxis
/*
 *create or replace function nombre_fun_trigger()
 *return trigger as 
 *$$ 
 *begin 
 *	return trigger as 
 *$$ 
 *begin 
 *	return [NEW, OLD, NULL]
 *end;
 * $$ language plpgsql;
 * create trigger nombre_trigger
 * {before | after} {insert | update | delete}
 * on nombre_tabla
 * for each {row  | statement}
 * execute nombre_fun_trigger();
 */

-- ejemplo
-- crear un trigger que valide que la esperanz de vida de un pais este dentro del rango
-- (0 - 100) antes de permitir la insercion o actualizacion 

-- 1. crear la funcion de trigger
create or replace function validar_esperanza_vida()
returns trigger as 
$$ 
begin 
	if new.lifeexpectancy is not null and (new.lifeexpectancy < 0 or 
		new.lifeexpectancy > 100) then 
		raise exception 'Esperanza de vida fuera del rango [0, 100] %', new.lifeexpectancy;
	end if;
	
	return new;
end;
$$ language plpgsql;


create trigger tg_validar_esperanza_vida
before insert or update on country
for each row 
execute function validar_esperanza_vida();

select lifeexpectancy from country c 
where code = 'COL';

update country set lifeexpectancy = -4 where code = 'COL';


