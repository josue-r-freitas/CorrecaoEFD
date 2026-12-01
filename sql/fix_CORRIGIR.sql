-- Ajuste CORRIGIR:
-- 1) atualizarDadosGerais passa a preencher cod_item do K200
-- 2) apos marcar 0200 nao referenciados, marca tambem 0190 orfaos
USE [CORRECAO]
GO

ALTER PROCEDURE [dbo].[CORRIGIR]
@nometabela nvarchar(50)
as
begin
	-- linhas de comando
	--EXEC ATUALIZAR_ESTOQUE_PRODUTO_2 @nometabela
	EXEC ATUALIZAR_ESTOQUE_PRODUTO @nometabela

	exec atualizarDadosGerais @nometabela

	exec atualizarH010 @nometabela

	exec incluirNovoH010 @nometabela

	exec atualizarH005 @nometabela

	exec incluirNovo0200 @nometabela

	exec incluirNovo0190 @nometabela

	exec [dbo].[MARCAR_0200_NAO_REFERENCIADOS] @nometabela

	-- Remove do EFD corrigido unidades 0190 que nao sao mais usadas em 0200/0220
	exec [dbo].[MARCAR_0190_NAO_REFERENCIADOS] @nometabela

	exec gerar_efd_corrigido @nometabela

	exec atualizarLinha '0990' --TOTALIZADOR DE LINHA DO BLOCO 0

	exec atualizarLinha 'H990' --TOTALIZADOR DE LINHA DO BLOCO H

	exec atualizarLinha '9990' --TOTALIZADOR DE LINHA DO BLOCO 9

	exec atualizarLinha '9900|0190', '0190'

	exec atualizarLinha '9900|0200', '0200' --TOTALIZADOR DE LINHA DO REGISTRO

	exec atualizarLinha '9900|H010', 'H010'

	exec atualizarLinha '9900|9900', '9900' --TOTALIZADOR DE LINHA DO BLOCO 9

	exec atualizarLinhaGeral

	select linha
	from efd_corrigido order by id
end
GO
