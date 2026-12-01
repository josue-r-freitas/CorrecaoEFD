CREATE  procedure [dbo].[incluirNovo0190]
@nometabela nvarchar(50)
as
begin

	declare @sql nvarchar(2000)
	declare @tab_produto_estoque nvarchar(50)

	set @tab_produto_estoque = 'PRODUTO_ESTOQUE_'+@nometabela

    delete from t0190_add

	set @sql = 
	'insert into t0190_add (linha) select DISTINCT ''|0190|''+p.unidade+''|UNIDADE ''+p.unidade+''|''
	 from h010_add e inner join (select a.CODIGO_ITEM, b.DESCRICAO,b.UNIDADE,sum(a.QUANTIDADE) as quantidade, max(a.VL_UNIT) as vl_unit 
  							     from '+@tab_produto_estoque +' a 
								       inner join (select id, CODIGO_ITEM, DESCRICAO, UNIDADE, QUANTIDADE, VL_UNIT, RANK () OVER ( PARTITION BY codigo_item ORDER BY id asc, quantidade desc) codigo_rank 
												   from '+@tab_produto_estoque+') b on a.ID = b.ID
								 where b.codigo_rank = 1 
								 group by a.CODIGO_ITEM, b.DESCRICAO,b.UNIDADE) p on p.codigo_item = e.cod_item
     where not exists (select 1 from '+@nometabela+' b 
	                   where trim(dbo.retornaConteudoColunaEFD(2,b.linha)) = trim(p.unidade)
					   and b.reg=''0190'')'
 
	--Executa cursor
	exec(@sql)
 end

