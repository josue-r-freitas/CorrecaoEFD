/****** Script do comando SelectTopNRows de SSMS  ******/
CREATE PROCEDURE [dbo].[MARCAR_0200_NAO_REFERENCIADOS]
@nometabela varchar(50)
as
begin
    declare @sql nvarchar(2000)

	set @sql = '
	UPDATE ['+@nometabela+'] 
	SET modificado = ''*''
	where not exists ( select 1 
						 from ['+@nometabela+'] t 
						 where TRIM(t.cod_item) = TRIM(['+@nometabela+'].cod_item) and t.reg <> ''0200'' )
	  AND NOT EXISTS ( SELECT 1 
					   FROM H010_add H 
					   WHERE TRIM(H.cod_item)=TRIM(['+@nometabela+'].cod_item) )
	  AND ['+@nometabela+'].linha LIKE ''|0200|%'''

	 exec(@sql)

end

