SELECT json_build_object('protocols',(SELECT json_agg(json_build_array(protocol_id,title) ORDER BY protocol_id) FROM atelier.protocols),'gear',(SELECT json_agg(json_build_array(gear_id,serial||' · '||model) ORDER BY gear_id) FROM atelier.gear),
 'technicians',(SELECT json_agg(json_build_array(technician_id,display_name) ORDER BY technician_id) FROM atelier.technicians),
 'tariffs',(SELECT json_agg(json_build_array(tariff_id,title||' · '||rate||' руб.') ORDER BY tariff_id) FROM atelier.tariffs)) AS result
