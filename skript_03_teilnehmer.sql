create or replace package pkg_teilnehmer as

    -- C: CREATE
   procedure create_teilnehmer (
      p_firma_id  in number,
      p_vorname   in varchar2,
      p_nachname  in varchar2,
      p_email     in varchar2,
      p_status_id in number default 1,
      p_new_id    out number
   );

    -- R: READ
   procedure read_teilnehmer (
      p_teilnehmer_id in number,
      p_teilnehmer_row out teilnehmer%rowtype
   );

    -- U: UPDATE
   procedure update_teilnehmer (
      p_teilnehmer_id in number,
      p_firma_id      in number default null,
      p_vorname       in varchar2 default null,
      p_nachname      in varchar2 default null,
      p_email         in varchar2 default null,
      p_status_id     in number default null
   );

    -- D: DELETE
   procedure delete_teilnehmer (
      p_teilnehmer_id in number
   );

end pkg_teilnehmer;
/

create or replace package body pkg_teilnehmer as

    -- C: CREATE
   procedure create_teilnehmer (
      p_firma_id  in number,
      p_vorname   in varchar2,
      p_nachname  in varchar2,
      p_email     in varchar2,
      p_status_id in number default 1,
      p_new_id    out number
   ) is
   begin
      insert into teilnehmer (
         firma_id,
         vorname,
         nachname,
         email,
         status_id
      ) values ( p_firma_id,
                 p_vorname,
                 p_nachname,
                 p_email,
                 p_status_id ) returning teilnehmerid into p_new_id;

   exception
      -- Hier fangen wir ab, falls eine Firma-ID übergeben wurde, die es nicht gibt
      when dup_val_on_index then
          raise_application_error(-20005, 'Teilnehmer-ID existiert bereits.');
      when others then
         -- ORA-02291 ist der Fehler für "Parent key not found" (Fremdschlüssel ungültig)
         if sqlcode = -2291 then
             raise_application_error(-20006, 'Fehler: Die angegebene Firma-ID oder Status-ID existiert nicht.');
         else
             raise_application_error(-20001, 'Fehler beim Erstellen des Teilnehmers: ' || sqlerrm);
         end if;
   end create_teilnehmer;

    -- R: READ
   procedure read_teilnehmer (
      p_teilnehmer_id  in number,
      p_teilnehmer_row out teilnehmer%rowtype
   ) is
   begin
      select *
        into p_teilnehmer_row
        from teilnehmer
       where teilnehmerid = p_teilnehmer_id;

   exception
      when no_data_found then
         p_teilnehmer_row := null;
      when others then
         raise_application_error(-20002, 'Fehler beim Lesen des Teilnehmers: ' || sqlerrm);
   end read_teilnehmer;

    -- U: UPDATE
   procedure update_teilnehmer (
      p_teilnehmer_id in number,
      p_firma_id      in number default null,
      p_vorname       in varchar2 default null,
      p_nachname      in varchar2 default null,
      p_email         in varchar2 default null,
      p_status_id     in number default null
   ) is
   begin
      update teilnehmer
         set
            firma_id = nvl(p_firma_id, firma_id),     -- Fremdschlüssel updatebar
            vorname = nvl(p_vorname, vorname),
            nachname = nvl(p_nachname, nachname),
            email = nvl(p_email, email),
            status_id = nvl(p_status_id, status_id)   -- Fremdschlüssel updatebar
       where teilnehmerid = p_teilnehmer_id;

      if sql%rowcount = 0 then
         raise_application_error(-20003, 'Teilnehmer mit ID ' || p_teilnehmer_id || ' nicht gefunden.');
      end if;

   exception
      when others then
         -- Auch beim Update prüfen wir auf ungültige Fremdschlüssel
         if sqlcode = -2291 then
             raise_application_error(-20006, 'Update fehlgeschlagen: Die neue Firma-ID oder Status-ID existiert nicht.');
         else
             raise_application_error(-20007, 'Fehler beim Update: ' || sqlerrm);
         end if;
   end update_teilnehmer;

    -- D: DELETE
   procedure delete_teilnehmer (
      p_teilnehmer_id in number
   ) is
   begin
      delete from teilnehmer
       where teilnehmerid = p_teilnehmer_id;

      if sql%rowcount = 0 then
         raise_application_error(-20004, 'Löschen fehlgeschlagen. Teilnehmer-ID ' || p_teilnehmer_id || ' nicht gefunden.');
      end if;
   end delete_teilnehmer;

end pkg_teilnehmer;
/
