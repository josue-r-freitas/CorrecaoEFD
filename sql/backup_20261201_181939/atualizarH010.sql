CREATE  procedure [dbo].[atualizarH010]
@nometabela nvarchar(50)
as
begin
	declare @id numeric(18)
	declare @sql nvarchar(2000)
	declare @sql_upd nvarchar(1000)
	declare @linhaefd nvarchar(1000)
	declare @linhaefdmodificada nvarchar(1000)
	declare @cod_item varchar(100)
	declare @qtd_nova numeric(18,0)
	declare @vl_item numeric(18,2)
	declare @tab_produto_estoque nvarchar(50)

	set @tab_produto_estoque = 'PRODUTO_ESTOQUE_'+@nometabela
	
	set @sql = 
	'DECLARE creg CURSOR FOR select t.id, t.cod_item, t.qtd_nova, t.vl_item, t.linha
	 FROM (select e.id,e.cod_item,(e.qtd + p.quantidade) qtd_nova, ( (e.qtd + p.quantidade) * e.vl_unit) as vl_item, e.linha
           from ' +@nometabela+ ' e 
		   inner join (select a.CODIGO_ITEM, b.DESCRICAO,b.UNIDADE,sum(a.QUANTIDADE) as quantidade, max(a.VL_UNIT) as vl_unit 
					   from '+@tab_produto_estoque +' a 
							 inner join (select id, CODIGO_ITEM, DESCRICAO, UNIDADE, QUANTIDADE, VL_UNIT, RANK () OVER ( PARTITION BY codigo_item ORDER BY id asc, quantidade desc) codigo_rank 
										from '+@tab_produto_estoque+') b on a.ID = b.ID
					   where b.codigo_rank = 1 
					   group by a.CODIGO_ITEM, b.DESCRICAO,b.UNIDADE) p on e.cod_item = p.CODIGO_ITEM
           where e.reg=''H010'' ) as t'




	--Executa cursor
	EXEC(@sql)
 
	--Abre cursor
	OPEN creg
	FETCH NEXT FROM creg
	INTO @id,@cod_item, @qtd_nova, @vl_item, @linhaefd

	--Percorre Cursor
	WHILE @@FETCH_STATUS = 0
	BEGIN
		set @qtd_nova = cast(@qtd_nova as numeric(18,3))
		set @vl_item = cast(@vl_item as numeric(18,2))

		SELECT @linhaefdmodificada = replace(@linhaefd,'|'+dbo.retornaConteudoColunaEFD(4,@linhaefd)+'|','|'+replace(cast(@qtd_nova as varchar(20)),'.',',')+'|')
		SELECT @linhaefdmodificada = replace(@linhaefdmodificada,'|'+dbo.retornaConteudoColunaEFD(6,@linhaefdmodificada)+'|','|'+replace(cast(@vl_item as varchar(20)),'.',',')+'|')

		set @sql_upd='update '+@nometabela+' set modificado = ''1'',
		              qtd = '+cast(@qtd_nova as varchar(50)) +',
					  vl_item = '+cast(@vl_item as varchar(50)) + ',
					  linha_fix = '''+@linhaefdmodificada + '''
		              where id = '+ cast(@id as varchar(100))

		exec(@sql_upd)

		FETCH NEXT FROM creg
		INTO @id,@cod_item, @qtd_nova, @vl_item, @linhaefd

	END
 
	--Fecha Cursor
	CLOSE creg
	DEALLOCATE creg
 
END

