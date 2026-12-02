-- fuente: IRGSTROSNSTROS_CLEAN.fmt L14952-L14991 | PR_VALIDA_PAGO_ANTERIOR
Function pr_valida_pago_anterior(solicitud number,fecha_snstro date) return varchar2 IS

  cursor c_lqdcnes is
      select lqt_fcha_dsde,lqt_fcha_hsta,vlq_vlor
        from lqdcnes_dtlle,vlres_lqdcion
       where lqt_nmro_slctud = solicitud
         and lqt_fcha_mra < fecha_snstro
         and lqt_estdo_lqdcion = '03'
         and lqt_nmro_slctud = vlq_nmro_slctud
         and lqt_tpo_lqdcion = vlq_tpo_lqdcion
         and lqt_prdo  = vlq_prdo
         and lqt_serie = vlq_serie
         and vlq_orgen not in ('V','E','N','A','R')
         order by lqt_fcha_dsde;
       
fechad   date;
fechah   date;
valor    number;
esta     varchar2(1):='N';

begin
   open  c_lqdcnes;
   loop
     fetch c_lqdcnes into fechad,fechah,valor;
     if c_lqdcnes%notfound  then
         exit;
     end if;
     if trunc(fecha_snstro) between trunc(fechad) and trunc(fechah) then
       esta := 'S';
       if valor <= 0 then
         esta := 'N';
       end if;
     end if;
   end loop;
   close c_lqdcnes;
   Return esta;
end;
