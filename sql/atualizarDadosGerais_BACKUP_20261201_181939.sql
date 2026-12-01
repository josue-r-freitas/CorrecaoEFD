USE [CORRECAO]
GO
IF OBJECT_ID(N'dbo.atualizarDadosGerais_BACKUP_20261201_181939', N'P') IS NOT NULL DROP PROCEDURE dbo.atualizarDadosGerais_BACKUP_20261201_181939
GO
CREATE PROCEDURE [dbo].[atualizarDadosGerais_BACKUP_20261201_181939]
@nometabela nvarchar(50)
as
begin
	declare @vsql nvarchar(2000)
	declare @tab_produto_estoque nvarchar(50)
	
	set @tab_produto_estoque = 'PRODUTO_ESTOQUE_'+@nometabela

	set @vsql = 
	'update '+@nometabela+'
	 set reg = substring(linha,2,4),
	 linha_fix = null,
	 modificado = 0,
	 cod_item = trim(case when substring(linha,1,6)=''|0200|'' then dbo.retornaConteudoColunaEFD(2,linha) 
		                 when substring(linha,1,6)=''|C170|'' then dbo.retornaConteudoColunaEFD(3,linha)
						 when substring(linha,1,6)=''|H010|'' then dbo.retornaConteudoColunaEFD(2,linha)
		            end),
	 qtd=cast(replace(trim(case when substring(linha,1,6)=''|H010|'' then dbo.retornaConteudoColunaEFD(4,linha)
		            end),'','',''.'') as numeric),
	vl_unit=cast(replace(trim(case when substring(linha,1,6)=''|H010|'' then dbo.retornaConteudoColunaEFD(5,linha)
		            end),'','',''.'') as numeric(18,6)),
	vl_item=cast(replace(trim(case when substring(linha,1,6)=''|H010|'' then dbo.retornaConteudoColunaEFD(6,linha)
		            end),'','',''.'') as numeric(18,2))			
					'

	 --where substring(linha,1,6) in (''|0200|'',''|C100|'', ''|C170|'', ''|H005|'', ''|H010|'')'

	 exec( @vsql )

	 set @vsql ='
	 UPDATE '+@tab_produto_estoque+' 
	 set VL_UNIT=1
	 WHERE VL_UNIT=0 OR VL_UNIT IS NULL '
	 exec( @vsql )

	set @vsql = 'update '+@nometabela+' set linha = replace(linha, ''**|**'', '''''''')'

	exec( @vsql )
end


GO
