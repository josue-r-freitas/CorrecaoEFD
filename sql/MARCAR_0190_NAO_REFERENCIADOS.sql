-- Marca registros 0190 cuja unidade nao e referenciada em 0200/0220
-- mantidos (modificado <> '*') nem nos novos 0200 (t0200_add).
USE [CORRECAO]
GO

CREATE OR ALTER PROCEDURE [dbo].[MARCAR_0190_NAO_REFERENCIADOS]
@nometabela varchar(50)
as
begin
    declare @sql nvarchar(max)

	set @sql = '
	UPDATE ['+@nometabela+']
	SET modificado = ''*''
	WHERE reg = ''0190''
	  AND NOT EXISTS (
			SELECT 1
			FROM ['+@nometabela+'] t
			WHERE t.reg = ''0200''
			  AND ISNULL(t.modificado, ''0'') <> ''*''
			  AND TRIM(dbo.retornaConteudoColunaEFD(6, t.linha)) = TRIM(dbo.retornaConteudoColunaEFD(2, ['+@nometabela+'].linha))
	  )
	  AND NOT EXISTS (
			SELECT 1
			FROM ['+@nometabela+'] t
			WHERE t.reg = ''0220''
			  AND ISNULL(t.modificado, ''0'') <> ''*''
			  AND TRIM(dbo.retornaConteudoColunaEFD(2, t.linha)) = TRIM(dbo.retornaConteudoColunaEFD(2, ['+@nometabela+'].linha))
	  )
	  AND NOT EXISTS (
			SELECT 1
			FROM t0200_add a
			WHERE TRIM(dbo.retornaConteudoColunaEFD(6, a.linha)) = TRIM(dbo.retornaConteudoColunaEFD(2, ['+@nometabela+'].linha))
	  )'

	exec(@sql)
end
GO
