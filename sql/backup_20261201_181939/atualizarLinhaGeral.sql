CREATE procedure [dbo].[atualizarLinhaGeral]
as
begin
	declare @qtdLinhas numeric(18) = 0

	select @qtdLinhas = count(*) from efd_corrigido
    
	update efd_corrigido
	set linha = '|9999|'+cast(@qtdLinhas as varchar(50))+'|',modificado='1'
	where substring(linha,1,6) = '|9999|'
 
END

