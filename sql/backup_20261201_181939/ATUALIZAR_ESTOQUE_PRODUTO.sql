CREATE PROCEDURE [dbo].[ATUALIZAR_ESTOQUE_PRODUTO]
@nometabela nvarchar(50)
AS
BEGIN
    declare @sql nvarchar(2000)

	declare @tab_produto_estoque nvarchar(50)

	set @tab_produto_estoque = 'PRODUTO_ESTOQUE_'+@nometabela
	
	set @sql =
	'UPDATE '+@tab_produto_estoque+'
	 SET '+@tab_produto_estoque+'.UNIDADE = ( SELECT TRIM(UNIDADE) 
	                   FROM ( SELECT PRODUTO.ID, 
						             PRODUTO.CODIGO_ITEM, 
							         PRODUTO.UNIDADE, 
									 RANK () OVER ( PARTITION BY PRODUTO.CODIGO_ITEM ORDER BY id asc) codigo_rank 
	                          FROM PRODUTO 
							 ) A
					   WHERE A.CODIGO_ITEM = '+@tab_produto_estoque+'.CODIGO_ITEM
					   AND a.codigo_rank = 1 )'
	exec(@sql)
 
 	set @sql ='
	UPDATE '+@tab_produto_estoque+'
	SET '+@tab_produto_estoque+'.DESCRICAO = isnull(( SELECT DESCRICAO 
	                           FROM ( SELECT PRODUTO.CODIGO_ITEM, 
							                 PRODUTO.DESCRICAO, 
											 RANK () OVER ( PARTITION BY PRODUTO.CODIGO_ITEM ORDER BY id asc) codigo_rank 
	                                  FROM PRODUTO 
									  WHERE PRODUTO.DESCRICAO NOT LIKE ''%|%''
										   ) A
							   WHERE A.CODIGO_ITEM = '+@tab_produto_estoque+'.CODIGO_ITEM
							   AND codigo_rank = 1 ),'+@tab_produto_estoque+'.DESCRICAO)'
	exec(@sql)

	set @sql ='
	UPDATE '+@tab_produto_estoque+'
	SET UNIDADE = ''UND''
	WHERE UNIDADE IS NULL'
	exec(@sql)
END

