CREATE  procedure [dbo].[incluirNovo0200]
@nometabela nvarchar(50)
as
begin

	declare @sql nvarchar(2000)
	declare @tab_produto_estoque nvarchar(50)

	set @tab_produto_estoque = 'PRODUTO_ESTOQUE_'+@nometabela

    delete from t0200_add

	update produto
	set DESCRICAO = replace(DESCRICAO, '**|**', '''')
	where DESCRICAO like '%**|**%'

	set @sql = '
		update '+@tab_produto_estoque+' 
		set DESCRICAO = replace(DESCRICAO, ''**|**'', '''''''')
		where DESCRICAO like ''%**|**%'''
    exec(@sql)

	set @sql = 
	'insert into t0200_add (cod_item, linha) select e.cod_item,''|0200|''+e.cod_item+''|''+trim(P.DESCRICAO)+''|||''+p.unidade+''|00|||||||''
	 from h010_add e inner join (select a.CODIGO_ITEM, b.DESCRICAO,b.UNIDADE,sum(a.QUANTIDADE) as quantidade, max(a.VL_UNIT) as vl_unit 
  							     from '+@tab_produto_estoque +' a 
								       inner join (select id, CODIGO_ITEM, DESCRICAO, UNIDADE, QUANTIDADE, VL_UNIT, RANK () OVER ( PARTITION BY codigo_item ORDER BY id asc, quantidade desc) codigo_rank 
												   from '+@tab_produto_estoque+') b on a.ID = b.ID
								 where b.codigo_rank = 1 
								 group by a.CODIGO_ITEM, b.DESCRICAO,b.UNIDADE) p on p.codigo_item = e.cod_item
     where not exists (select 1 from '+@nometabela+' b where b.cod_item = e.cod_item and b.reg=''0200'')'
 
	--Executa cursor
	exec(@sql)


 end

