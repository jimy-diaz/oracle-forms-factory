-- Packages/PK_TERCEROS.pkb, líneas 391-415
   391|    FUNCTION f_Nombres(p_Numero_Documento NUMBER, p_Tipo_Documento VARCHAR2) RETURN VARCHAR2 IS
   392|       v_Nombre                           Pkg_Api.t_Nombres;
   393|       V_Nombret                          Juridicos.Razon_Social%type;
   394|    BEGIN
   395|       IF p_Tipo_Documento = 'ww' THEN
   396|          v_Nombre.p_Secuencia_Tercero := p_Numero_Documento;
   397|       ELSE
   398|          v_Nombre.p_Numero_Documento := p_Numero_Documento;
   399|          v_Nombre.p_Tipo_Documento   := p_Tipo_Documento;
   400|       END IF;
   401|       Pkg_Api.Prc_Retorna_Nombres(v_Nombre);
   402|       IF V_Nombre.p_tipo_tercero = 'JURIDICOS' THEN
   403|         V_Nombret := V_Nombre.p_nombres;
   404|       ELSE
   405|         v_Nombret := ltrim(rtrim(V_Nombre.P_Primer_Apellido))|| ' ' ||ltrim(rtrim(V_Nombre.P_Segundo_Apellido)) || ' ' ||
   406|                          ltrim(rtrim(V_Nombre.P_Primer_Nombre)) || ' ' ||  ltrim(rtrim(V_Nombre.P_Segundo_Nombre));
   407| 
   408|       END IF;
   409|       Gt_Nombres := v_Nombre;
   410|       RETURN(V_Nombret);
   411| 
   412|    EXCEPTION
   413|       WHEN OTHERS THEN
   414|          Raise_Application_Error(-20700, 'error consultando los nombres del tercero ' || SQLERRM);
   415|    END f_Nombres;
