-- Add Jugón 234 commemoratives without changing existing inventory.
do $seed$
declare actor uuid := 'c657cfab-0e5d-5a10-8655-5ab264ca3f9f'; c uuid; series uuid; item jsonb; sid uuid;
begin
 select id into strict c from public.collections where slug='laliga-este-2026-27';
 insert into public.sticker_series(name) values('Cromos Conmemorativos') on conflict(name) do nothing;
 select id into strict series from public.sticker_series where name='Cromos Conmemorativos';
 for item in select * from jsonb_array_elements($items$[{"id":"3a96c093-8650-4dd9-9b25-754c30d01b11","name":"Esta colección pertenece a…","order":662,"notes":["Revista Jugón 234; primera hoja, posición izquierda. Sin numeración impresa verificada."],"sources":[{"name":"Cromolista","url":"https://cromolista.com/coleccion/liga-este-2026-27","number":"1","nameInSource":"Esta colección pertenece a…"},{"name":"Magoland","url":"https://magoland.es/colecciones/liga-este-2026-27/","number":"Izquierda","nameInSource":"Esta colección pertenece a…"},{"name":"De Cromos con JR — Checklist","url":"https://www.decromosconjr.es/liga-este-2026-27-listado-checklist/","number":"Izquierda","nameInSource":"Esta colección pertenece a…"}]},{"id":"3a96c093-8650-4dd9-9b25-754c30d01b12","name":"Escudos equipos Liga 2026-27","order":663,"notes":["Revista Jugón 234; primera hoja, posición derecha. Sin numeración impresa verificada."],"sources":[{"name":"Cromolista","url":"https://cromolista.com/coleccion/liga-este-2026-27","number":"2","nameInSource":"Escudos equipos Liga 2026-27"},{"name":"Magoland","url":"https://magoland.es/colecciones/liga-este-2026-27/","number":"Derecha","nameInSource":"Escudos equipos Liga 2026-27"},{"name":"De Cromos con JR — Checklist","url":"https://www.decromosconjr.es/liga-este-2026-27-listado-checklist/","number":"Derecha","nameInSource":"Escudos equipos Liga 2026-27"}]}]$items$::jsonb) loop
 sid:=(item->>'id')::uuid;
 insert into public.stickers(id,collection_id,official_code,name,series_id,edition,variant,sticker_type,source_url,corroboration_url,verified_at,verified_by,published,catalog_section,catalog_order,catalog_review,catalog_number_status,catalog_notes,catalog_sources,verification_method)
 values(sid,c,'S/N',item->>'name',series,'Edición por confirmar','base','especial',item->'sources'->0->>'url',item->'sources'->1->>'url',now(),actor,true,'conmemorativos',(item->>'order')::integer,'cross_checked','unnumbered',item->'notes',item->'sources','cross_checked_sources');
 insert into public.sticker_catalog_revisions(sticker_id,actor_id,new_data) select sid,actor,to_jsonb(s) from public.stickers s where id=sid;
 end loop;
 insert into public.audit_logs(actor_id,action,details) values(actor,'catalogue_jugon_234_publication',jsonb_build_object('added',2,'officially_complete',false));
end $seed$;
