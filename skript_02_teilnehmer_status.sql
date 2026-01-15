create or replace package pkg_teilnehmer_status as

    -- C: CREATE
   procedure create_status (
      p_status_name in varchar2,
      p_new_id      out number
   );

    -- R: READ
   procedure read_status (
      p_status_id  in number,
      p_status_row out teilnehmer_status%rowtype
   );

    -- U: UPDATE
   procedure update_status (
      p_status_id   in number,
      p_status_name in varchar2 default null
   );

    -- D: DELETE
   procedure delete_status (
      p_status_id in number
   );

end pkg_teilnehmer_status;
/

create or replace package body pkg_teilnehmer_status as

    -- C: CREATE
   procedure create_status (
      p_status_name in varchar2,
      p_new_id      out number
   ) is
   begin
      insert into teilnehmer_status (
         status_name
      ) values ( p_status_name ) returning status_id into p_new_id;

   exception
      when others then
         raise_application_error(
            -20001,
            'Fehler beim Erstellen des Status: ' || sqlerrm
         );
   end create_status;

    -- R: READ
   procedure read_status (
      p_status_id  in number,
      p_status_row out teilnehmer_status%rowtype
   ) is
   begin
      select *
        into p_status_row
        from teilnehmer_status
       where status_id = p_status_id;

   exception
      when no_data_found then
         p_status_row := null;
      when others then
         raise_application_error(
            -20002,
            'Fehler beim Lesen des Status: ' || sqlerrm
         );
   end read_status;

    -- U: UPDATE
   procedure update_status (
      p_status_id   in number,
      p_status_name in varchar2 default null
   ) is
   begin
      update teilnehmer_status
         set
            status_name = nvl(
               p_status_name,
               status_name
            )
       where status_id = p_status_id;

      if sql%rowcount = 0 then
         raise_application_error(
            -20003,
            'Status mit ID '
            || p_status_id
            || ' nicht gefunden.'
         );
      end if;
   end update_status;

    -- D: DELETE
   procedure delete_status (
      p_status_id in number
   ) is
   begin
      delete from teilnehmer_status
       where status_id = p_status_id;

      if sql%rowcount = 0 then
         raise_application_error(
            -20004,
            'Löschen fehlgeschlagen. Status-ID '
            || p_status_id
            || ' nicht gefunden.'
         );
      end if;
   end delete_status;

end pkg_teilnehmer_status;
/
