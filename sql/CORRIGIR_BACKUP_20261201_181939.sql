-- Backup automatico da procedure CORRIGIR
-- Data: 2026-12-01 18:19:39
-- Banco: CORRECAO
-- Objeto: dbo.CORRIGIR

USE [CORRECAO]
GO

IF OBJECT_ID(N'dbo.CORRIGIR_BACKUP_20261201_181939', N'P') IS NOT NULL
    DROP PROCEDURE dbo.CORRIGIR_BACKUP_20261201_181939
GO

CREATE PROCEDURE [dbo].[CORRIGIR_BACKUP_20261201_181939]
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
