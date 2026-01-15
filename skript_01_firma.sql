create or replace package pkg_firma as

    -- C: CREATE
   procedure create_firma (
      p_firma_name in varchar2,
      p_adresse    in varchar2,
      p_email      in varchar2,
      p_kommentar  in varchar2 default null,
      p_new_id     out number
   );

    -- R: READ
   procedure read_firma (
      p_firma_id  in number,
      p_firma_row out firma%rowtype
   );

    -- U: UPDATE
   procedure update_firma (
      p_firma_id   in number,
      p_firma_name in varchar2 default null,
      p_adresse    in varchar2 default null,
      p_email      in varchar2 default null,
      p_kommentar  in varchar2 default null
   );

    -- D: DELETE
   procedure delete_firma (
      p_firma_id in number
   );

end pkg_firma;
/

create or replace package body pkg_firma as

    -- C: CREATE
   procedure create_firma (
      p_firma_name in varchar2,
      p_adresse    in varchar2,
      p_email      in varchar2,
      p_kommentar  in varchar2 default null,
      p_new_id     out number
   ) is
   begin
      insert into firma (
         firma_name,
         rechnungsadresse,
         email_rechnungsversand,
         kommentar
      ) values ( p_firma_name,
                 p_adresse,
                 p_email,
                 p_kommentar ) returning firma_id into p_new_id;

   exception
      when others then
         raise_application_error(
            -20001,
            'Fehler beim Erstellen der Firma: ' || sqlerrm
         );
   end create_firma;

    -- R: READ
   procedure read_firma (
      p_firma_id  in number,
      p_firma_row out firma%rowtype
   ) is
   begin
      select *
        into p_firma_row
        from firma
       where firma_id = p_firma_id;

   exception
      when no_data_found then
         p_firma_row := null;
      when others then
         raise_application_error(
            -20002,
            'Fehler beim Lesen der Firma: ' || sqlerrm
         );
   end read_firma;

    -- U: UPDATE
   procedure update_firma (
      p_firma_id   in number,
      p_firma_name in varchar2 default null,
      p_adresse    in varchar2 default null,
      p_email      in varchar2 default null,
      p_kommentar  in varchar2 default null
   ) is
   begin
      update firma
         set firma_name = nvl(
         p_firma_name,
         firma_name
      ),
             rechnungsadresse = nvl(
                p_adresse,
                rechnungsadresse
             ),
             email_rechnungsversand = nvl(
                p_email,
                email_rechnungsversand
             ),
             kommentar = nvl(
                p_kommentar,
                kommentar
             )
       where firma_id = p_firma_id;

      if sql%rowcount = 0 then
         raise_application_error(
            -20003,
            'Firma mit ID '
            || p_firma_id
            || ' nicht gefunden.'
         );
      end if;
   end update_firma;

    -- D: DELETE
   procedure delete_firma (
      p_firma_id in number
   ) is
   begin
      delete from firma
       where firma_id = p_firma_id;

      if sql%rowcount = 0 then
         raise_application_error(
            -20004,
            'Löschen fehlgeschlagen. ID '
            || p_firma_id
            || ' nicht gefunden.'
         );
      end if;
   end delete_firma;

end pkg_firma;
/

