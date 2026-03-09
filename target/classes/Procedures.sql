CREATE DATABASE aulamaven01
GO
USE aulamaven01
GO
CREATE TABLE pessoa (
id			INT				NOT NULL,
nome		VARCHAR(100)	NOT NULL,
nascimento	DATE			NOT NULL,
email		VARCHAR(80)		NOT NULL
PRIMARY KEY (id)
)




/*STORED PROCEDURES - Procedimentos Armazenados

Entrada de n parâmetros
Saída escalar de n parâmetros
Aceitam DDL
Aceitam DML
Aceitam Raise Error
Aceitam Chamadas de Stored Procedures
Permitem fazer tratamento de regras de negócio diretamente no BD

Criar procedure:

CREATE PROCEDURE sp_nome (variáveis de entrada - com tipo)
AS
.
.
.

Chamar Procedure (CALL)
SQL Server	- EXEC sp_nome param
Oracle		- EXECUTE sp_nome param
MySQL		- CALL sp_nome param
*/
/*Exemplo 1 - Operação com 2 parâmetros de entrada e 1 de saída*/
CREATE PROCEDURE sp_soma(@valor1 INT, @valor2 INT, @res INT OUTPUT)
AS
	SET @res = @valor1 + @valor2
--	PRINT (@res)

DECLARE @reslt INT
EXEC sp_soma 10, 20, @reslt OUTPUT
PRINT @reslt


/*
Criar uma SP que trate regras de negócio de Pessoa e permita fazer
as operações de Insert (I), Update (U) ou Delete (D) já com
regras tratadas
*/

--Pessoa deve ser maior de idade para fazer insert ou update
CREATE PROCEDURE sp_idade (@nasc DATE, @valido BIT OUTPUT)
AS
	DECLARE @idade INT
	SET @idade = DATEDIFF(DAY, @nasc, GETDATE()) / 365
--	PRINT (@idade)

	IF (@idade >= 18)
	BEGIN
		SET @valido = 1
	END
	ELSE
	BEGIN
		SET @valido = 0
	END

DECLARE @valid1 BIT
EXEC sp_idade '1982-09-22', @valid1 OUTPUT
PRINT @valid1

DECLARE @valid2 BIT
EXEC sp_idade '2014-09-22', @valid2 OUTPUT
PRINT @valid2

DECLARE @valid3 BIT
EXEC sp_idade NULL, @valid3 OUTPUT
PRINT @valid3

CREATE PROCEDURE sp_pessoa (@cod CHAR(1), @id INT, @nome VARCHAR(100),
							@nasc DATE, @email VARCHAR(80),
							@saida VARCHAR(100) OUTPUT)
AS
	DECLARE @valido_idade BIT
	IF (UPPER(@cod) = 'D' AND @id IS NOT NULL)
	BEGIN
		DELETE pessoa WHERE id = @id
		SET @saida = 
			'Pessoa #'+CAST(@id AS VARCHAR(5))+' excluida com sucesso'
	END
	ELSE
	BEGIN
		IF (UPPER(@cod) = 'D' AND @id IS NULL)
		BEGIN
			RAISERROR('Insira um ID Válido', 16, 1)
		END
		EXEC sp_idade @nasc, @valido_idade OUTPUT
		IF (@valido_idade = 1)
		BEGIN
			IF (@cod = 'I')
			BEGIN
				INSERT INTO pessoa VALUES
				(@id, @nome, @nasc, @email)

				SET @saida = @nome + ' inserido com sucesso'
			END
			ELSE
			BEGIN
				IF (@cod = 'U')
				BEGIN
					UPDATE pessoa
					SET id = @id, nome = @nome, 
						nascimento = @nasc, email = @email
					WHERE id = @id

					SET @saida = @nome + ' atualizado com sucesso'
				END
				ELSE
				BEGIN
					RAISERROR('Operacao invalida', 16, 1)
				END
			END
		END
		ELSE
		BEGIN
			RAISERROR('Insira data de nascimento valida', 16, 1)
		END
	END

--Excluir procedure
DROP PROCEDURE sp_pessoa

DECLARE @saida1 VARCHAR(100)
EXEC sp_pessoa 'I', 1001, 'Xoxi Guce', '2020-01-19', 
			   'xoxi@email.com', @saida1 OUTPUT
PRINT (@saida1)

DECLARE @saida2 VARCHAR(100)
EXEC sp_pessoa 'I', 1001, 'Xoxi Guce', '2000-01-19', 
			   'xoxi@email.com', @saida2 OUTPUT 
PRINT (@saida2)

DECLARE @saida3 VARCHAR(100)
EXEC sp_pessoa 'I', 1002, 'Bouzy Pyaol', '1990-10-09', 
			   'bouzy@email.com', @saida3 OUTPUT 
PRINT (@saida3)

SELECT * FROM pessoa

DECLARE @saida4 VARCHAR(100)
EXEC sp_pessoa 'U', 1002, 'Bouzy Pyaol', '2019-10-09', 
			   'bouzy@email.com', @saida4 OUTPUT 
PRINT (@saida4)

DECLARE @saida5 VARCHAR(100)
EXEC sp_pessoa 'U', 1002, 'Bouzy Payol', '1990-09-09', 
			   'bouzy@email.com', @saida5 OUTPUT 
PRINT (@saida5)

DECLARE @saida6 VARCHAR(100)
EXEC sp_pessoa 'D', NULL, NULL, NULL, NULL, @saida6 OUTPUT 
PRINT (@saida6)

DECLARE @saida7 VARCHAR(100)
EXEC sp_pessoa 'D', 1002, NULL, NULL, NULL, @saida7 OUTPUT 
PRINT (@saida7)

DECLARE @saida8 VARCHAR(100)
EXEC sp_pessoa 'J', 1002, 'Bouzy Payol', '1990-09-09', 
			   'bouzy@email.com', @saida8 OUTPUT 
PRINT (@saida8)
