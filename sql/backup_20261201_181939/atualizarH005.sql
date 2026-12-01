CREATE procedure [dbo].[atualizarH005]
@nometabela nvarchar(50)
as
begin
	declare @sql nvarchar(2000)
	declare @sql_upd nvarchar(1000)
	declare @vl_item numeric(18,2)
	
	set @sql = 
	'DECLARE creg CURSOR FOR select sum(t.vl_item) as vl_item
           from ( select e.vl_item from ' +@nometabela+ ' e
                  where e.reg=''H010'' 
		          union all
				  select vl_item from h010_add ) as t
		   '

	--Executa cursor
	EXEC(@sql)
 
	--Abre cursor
	OPEN creg
	FETCH NEXT FROM creg
	INTO @vl_item

	--Percorre Cursor
	WHILE @@FETCH_STATUS = 0
	BEGIN
		set @vl_item = cast(@vl_item as numeric(18,2))

		set @sql_upd='update '+@nometabela+' set modificado = ''1'',
					  vl_item = '+cast(@vl_item as varchar(50)) + ',
					  linha_fix = replace(linha,''|''+dbo.retornaConteudoColunaEFD(3,linha)+''|'',''|''+replace('+cast(@vl_item as varchar(50))+',''.'','','')+''|'') 
		              where reg = ''H005'' '
		exec(@sql_upd)

		FETCH NEXT FROM creg
		INTO @vl_item

	END
 
	--Fecha Cursor
	CLOSE creg
	DEALLOCATE creg
 
END

