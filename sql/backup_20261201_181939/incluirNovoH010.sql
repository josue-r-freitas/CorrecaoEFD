CREATE  procedure [dbo].[incluirNovoH010]
@nometabela nvarchar(50)
as
begin

	declare @sql nvarchar(2000)
	declare @tab_produto_estoque nvarchar(50)

	set @tab_produto_estoque = 'PRODUTO_ESTOQUE_'+@nometabela

    delete from h010_add

	set @sql = 
	'insert into h010_add (cod_item, vl_item, linha) select p.CODIGO_ITEM,CAST(round(P.QUANTIDADE*P.VL_UNIT,2) AS numeric(18,2)),
	''|H010|''+p.CODIGO_ITEM+''|''+P.UNIDADE+''|''+replace(CAST(P.QUANTIDADE AS VARCHAR(20)),''.'','','')+''|''+replace(CAST(P.VL_UNIT AS VARCHAR(20)),''.'','','')+''|''+
	 replace(cast(CAST(round(P.QUANTIDADE*P.VL_UNIT,2) AS numeric(18,2)) as varchar(20)),''.'','','')+''|0|||11601001||''
	 from ( select a.CODIGO_ITEM, b.DESCRICAO,b.UNIDADE,sum(a.QUANTIDADE) as quantidade, max(a.VL_UNIT) as vl_unit 
			from '+@tab_produto_estoque +' a 
					inner join (select id, CODIGO_ITEM, DESCRICAO, UNIDADE, QUANTIDADE, VL_UNIT, RANK () OVER ( PARTITION BY codigo_item ORDER BY id asc, quantidade desc) codigo_rank 
							from '+@tab_produto_estoque+') b on a.ID = b.ID
			where b.codigo_rank = 1 
			group by a.CODIGO_ITEM, b.DESCRICAO,b.UNIDADE ) p
	 where not exists (select 1 from '+@nometabela+' e where e.cod_item = p.CODIGO_ITEM and e.reg=''H010'')'
 
	--Executa cursor
	EXEC(@sql)
 end

