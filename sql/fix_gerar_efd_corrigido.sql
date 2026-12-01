-- Fix: excluir 0190 marcados como nao referenciados (modificado = '*')
USE [CORRECAO]
GO

ALTER procedure [dbo].[gerar_efd_corrigido]
@nometabela nvarchar(50)
as
begin
	declare @vsql nvarchar(2000)

	delete from efd_corrigido

	-- inserir bloco 0: ate 0190 existente (somente unidades ainda referenciadas)
	set @vsql = 'insert into efd_corrigido (linha, modificado)
                  SELECT case when modificado = ''1'' then REPLACE(linha_fix,CHAR(13) + Char(10) ,'' '') else REPLACE(linha,CHAR(13) + Char(10) ,'' '') end
                  ,[modificado]
                  FROM '+@nometabela+'
                  where reg in (''0000'',''0001'',''0002'',''0005'',''0015'',''0100'',''0150'',
				  ''0175'')
                  order by id'
	exec(@vsql)

	set @vsql = 'insert into efd_corrigido (linha, modificado)
                  SELECT case when modificado = ''1'' then REPLACE(linha_fix,CHAR(13) + Char(10) ,'' '') else REPLACE(linha,CHAR(13) + Char(10) ,'' '') end
                  ,[modificado]
                  FROM '+@nometabela+'
                  where reg = ''0190'' AND ISNULL(modificado, ''0'') <> ''*''
                  order by id'
	exec(@vsql)

	-- inserir bloco 0: novos 0190
	insert into efd_corrigido (linha, modificado)
    SELECT linha,'+'
	from t0190_add
    order by id

		-- inserir bloco 0: do 0200 ate 0220 existente
	set @vsql = 'insert into efd_corrigido (linha, modificado)
                  SELECT case when modificado = ''+'' then REPLACE(linha_fix,CHAR(13) + Char(10) ,'' '') else REPLACE(linha,CHAR(13) + Char(10) ,'' '') end
                  ,[modificado]
                  FROM '+@nometabela+'
                  where reg in (''0200'',''0205'',''0206'',''0210'',''0220'',''0221'') AND modificado <> ''*''
                  order by id'
	exec(@vsql)

	-- inserir bloco 0: novos 0200
	insert into efd_corrigido (linha, modificado)
    SELECT linha,'+'
	from t0200_add
    order by id

	-- inserir bloco 0: ate 0300 em diante
	set @vsql = 'insert into efd_corrigido (linha, modificado)
                  SELECT case when modificado = ''1'' then REPLACE(linha_fix,CHAR(13) + Char(10) ,'' '') else REPLACE(linha,CHAR(13) + Char(10) ,'' '') end
                  ,[modificado]
                  FROM '+@nometabela+'
                  where reg in (''0300'',''0305'',''0400'',''0450'',''0460'',''0500'',''0600'',''0990'')
                  order by id'
	exec(@vsql)

	-- inserir bloco b: ate B001 em diante
	set @vsql = 'insert into efd_corrigido (linha, modificado)
                  SELECT case when modificado = ''1'' then REPLACE(linha_fix,CHAR(13) + Char(10) ,'' '') else REPLACE(linha,CHAR(13) + Char(10) ,'' '') end
                  ,[modificado]
                  FROM '+@nometabela+'
                  where reg in (''B001'',''B020'',''B025'',''B030'',''B035'',''B350'',''B420'',''B440'',''B460'',''B470'',''B500'',
				  ''B510'',''B990'')
                  order by id'
	exec(@vsql)

	-- inserir bloco c,d,e,g,h
	set @vsql = 'insert into efd_corrigido (linha, modificado)
                  SELECT case when modificado = ''1'' then REPLACE(linha_fix,CHAR(13) + Char(10) ,'' '') else REPLACE(linha,CHAR(13) + Char(10) ,'' '') end
                  ,[modificado]
                  FROM '+@nometabela+'
                  where (reg like ''C%'' or reg like ''D%'' or reg like ''E%'' or reg like ''G%'' or reg like ''H%'') and reg <> ''H990''
                  order by id'
	exec(@vsql)

	-- inserir bloco H: novos H010
	insert into efd_corrigido (linha, modificado)
    SELECT linha,'+'
	from H010_add
    order by id

	set @vsql = 'insert into efd_corrigido (linha, modificado)
                  SELECT case when modificado = ''1'' then REPLACE(linha_fix,CHAR(13) + Char(10) ,'' '') else REPLACE(linha,CHAR(13) + Char(10) ,'' '') end
                  ,[modificado]
                  FROM '+@nometabela+'
                  where reg = ''H990''
                  order by id'
	exec(@vsql)

	-- inserir blocos K,1,9
	set @vsql = 'insert into efd_corrigido (linha, modificado)
                  SELECT case when modificado = ''1'' then REPLACE(linha_fix,CHAR(13) + Char(10) ,'' '') else REPLACE(linha,CHAR(13) + Char(10) ,'' '') end
                  ,[modificado]
                  FROM '+@nometabela+'
                  where (reg like ''K%'' or reg like ''1%'' or reg like ''9%'')
                  order by id'
	exec(@vsql)

end
GO
