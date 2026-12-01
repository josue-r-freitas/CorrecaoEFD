CREATE procedure [dbo].[atualizarLinha]
@bloco nvarchar(50),
@reg nvarchar(4)='' -- totalizador do bloco. Senão totalizador do registro
as
begin
	declare @qtdLinhas numeric(18) = 0
	declare @tamanho smallint = 0
	declare @like varchar(50) = ''

	if @reg = '' begin
	   select @like = substring(@bloco,1,1)
	   set @tamanho = 6 -- ex.: |0990|
	end
    else begin
	   select @like = @reg
	   set @tamanho = 11 -- ex.: |9900|0190|
	end

	select @qtdLinhas = count(*) from efd_corrigido
	where linha like '|'+ @like +'%'
    
	update efd_corrigido
	set linha = '|'+@bloco+'|'+cast(@qtdLinhas as varchar(50))+'|',modificado='1'
	where substring(linha,1,@tamanho) = '|'+@bloco+'|'
 
END

