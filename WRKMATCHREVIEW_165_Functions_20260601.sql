USE [WRKMATCHREVIEW]
GO
/****** Object:  UserDefinedFunction [dbo].[BasicAuthHeader]    Script Date: 6/1/2026 8:41:58 AM ******/
SET ANSI_NULLS OFF
GO
SET QUOTED_IDENTIFIER OFF
GO
CREATE FUNCTION [dbo].[BasicAuthHeader](@username [nvarchar](max), @password [nvarchar](max))
RETURNS [nvarchar](max) WITH EXECUTE AS CALLER
AS 
EXTERNAL NAME [Syniti_CLR_API].[UserDefinedFunctions].[BasicAuthHeader]
GO
/****** Object:  UserDefinedFunction [dbo].[boaGetWord]    Script Date: 6/1/2026 8:41:58 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*Copyright (c) 2004 BackOffice Associates, Inc.  All rights reserved. */
/*			Modification Log 			 */
/* Date   		Programmer		Mod No 	 */
/* ------------------------------------------------------------------------------------------------------- */
/*06/22/2004				0		 */
/* This function takes two arguments.  The first is a string and the second is */
/* an int.  The second argument is the index of the word that you want to */
/* from the string.							*/
/* Example: boaGetWord('Hello how are you today', 4) = you		*/
/* 	      boaGetWord('Hello how are you today, 2) = how		*/

CREATE FUNCTION [dbo].[boaGetWord]
(
  @varString AS NVARCHAR(2000),
  @intPosition AS INTEGER)
RETURNS NVARCHAR(2000)
AS
BEGIN
	DECLARE @i AS INTEGER
	DECLARE @j AS INTEGER
	DECLARE @k AS INTEGER
	DECLARE @varResult AS NVARCHAR(2000)

	SET @j = 0
	SET @k = 1
	SET @i = 1
	SET @varString = WRKMATCHREVIEW.dbo.boaTrim(@varString)
						 + ' ^'

	WHILE( @i <= Len(@varString) )
	BEGIN
		IF ( Substring(@varString, @i, 1) = ' '
			  OR Substring(@varString, @i, 1) = '.'
			  /*OR Substring(@varString, @i, 1) = '&'*/
			  OR Substring(@varString, @i, 1) = ','
			  /*OR Substring(@varString, @i, 1) = '-'*/
			  OR Substring(@varString, @i, 1) = '_'
			  OR Substring(@varString, @i, 1) = '|')
		   AND Substring(@varString, @k, @i - @k + 1) <> ' '
		BEGIN
			SET @j = @j + 1

			IF @j = @intPosition
			   AND Substring(@varString, @k, @i - @k + 1) <> '^'
			BEGIN
				--SET @varResult = Ltrim(Rtrim(Substring(@varString, @k, @i - @k + 1)))
				SET @varResult = /*REPLACE(*//*REPLACE(*/REPLACE(REPLACE(REPLACE(REPLACE(Ltrim(Rtrim(Substring(@varString, @k, @i - @k + 1))), '.', '')/*, '&', '')*/, ',', '')/*, '-', '')*/, '_', ''), '|', '')

				RETURN @varResult

			END
			ELSE
			BEGIN
				SET @k = @i + 1
			END
		END

		SET @i = @i + 1
	END

	IF @j < @intPosition
	BEGIN
		SET @varResult = NULL
	END
	ELSE
	BEGIN
		SET @varResult = Substring(@varString, @k, 2000)
		--SET @varResult = REPLACE(Substring(@varString, @k, 2000), '_', '')
	END

	RETURN @varResult


END




GO
/****** Object:  UserDefinedFunction [dbo].[boaGetWordWithoutSpace]    Script Date: 6/1/2026 8:41:58 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
 
/*Copyright (c) 2004 BackOffice Associates, Inc.  All rights reserved. */
/*			Modification Log 			 */
/* Date   		Programmer		Mod No 	 */
/* ------------------------------------------------------------------------------------------------------- */
/*06/22/2004				0		 */
/* This function takes two arguments.  The first is a string and the second is */
/* an int.  The second argument is the index of the word that you want to */
/* from the string.							*/
/* Example: boaGetWordWithoutSpace('Hello how are you today', 4) = you		*/
/* 	      boaGetWordWithoutSpace('Hello how are you today, 2) = how		*/
 
CREATE FUNCTION [dbo].[boaGetWordWithoutSpace]
(
  @varString AS NVARCHAR(2000),
  @intPosition AS INTEGER)
RETURNS NVARCHAR(2000)
AS
BEGIN
	DECLARE @i AS INTEGER
	DECLARE @j AS INTEGER
	DECLARE @k AS INTEGER
	DECLARE @varResult AS NVARCHAR(2000)
 
	SET @j = 0
	SET @k = 1
	SET @i = 1
	SET @varString = REPLACE(@varString, ' ', '$') --WRKMATCHREVIEW.dbo.boaTrim(@varString)
						 + ' ^'
 
	WHILE( @i <= Len(@varString) )
	BEGIN
		IF ( Substring(@varString, @i, 1) = ' '
			  OR Substring(@varString, @i, 1) = '.'
			  /*OR Substring(@varString, @i, 1) = '&'*/
			  OR Substring(@varString, @i, 1) = ','
			  /*OR Substring(@varString, @i, 1) = '-'*/ 
			  OR Substring(@varString, @i, 1) = '_'
			  OR Substring(@varString, @i, 1) = '|')
		   AND Substring(@varString, @k, @i - @k + 1) <> ' '
		BEGIN
			SET @j = @j + 1
 
			IF @j = @intPosition
			   AND Substring(@varString, @k, @i - @k + 1) <> '^'
			BEGIN
				--SET @varResult = Ltrim(Rtrim(Substring(@varString, @k, @i - @k + 1)))
				SET @varResult = /*REPLACE(*/REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Ltrim(Rtrim(Substring(@varString, @k, @i - @k + 1))), '.', ''), '.', ''), ',', '')/*, '-', '')*/, '_', ''), '|', '')
 
				RETURN REPLACE(@varResult, '$',' ')
			END
			ELSE
			BEGIN
				SET @k = @i + 1
			END
		END
 
		SET @i = @i + 1
	END
 
	IF @j < @intPosition
	BEGIN
		SET @varResult = NULL
	END
	ELSE
	BEGIN
		SET @varResult = Substring(@varString, @k, 2000)
		--SET @varResult = REPLACE(Substring(@varString, @k, 2000), '_', '')
	END
 
	RETURN REPLACE(@varResult, '$',' ')

 
END
 
GO
/****** Object:  UserDefinedFunction [dbo].[boaStripSpace]    Script Date: 6/1/2026 8:41:58 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 

/*Copyright (c) 2004 BackOffice Associates, Inc.  All rights reserved. */
/*      Modification Log        */
/* Date       Programmer    Mod No   */
/* ------------------------------------------------------------------------------------------------------ */
/*06/24/2004          0     */
/* This function strips out all occurrances of the string @Strip from the string @String */

 

CREATE FUNCTION [dbo].[boaStripSpace]
(
  @String NVARCHAR(2000))
RETURNS NVARCHAR(2000)
AS
BEGIN
  DECLARE @i INTEGER
  DECLARE @Result NVARCHAR(2000)

 

  SET @i=1
  SET @Result =@String

 

  WHILE( @i <= 1 )
  BEGIN
    SET @Result = Rtrim(Ltrim(Replace(@Result, Substring(' ', @i, 1), '')))
    SET @i=@i + 1
  END

 

  RETURN ( @Result )
END
GO
/****** Object:  UserDefinedFunction [dbo].[boaTrim]    Script Date: 6/1/2026 8:41:58 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*Copyright (c) 2004 BackOffice Associates, Inc.  All rights reserved. */
/*                    Modification Log                  */
/* Date               Programmer                    Mod No   */
/* ----------------------------------------------------------------------- */
/* 06/16/2004                                0         */
/* This function will trim any spaces from the beginning and the end of */
/* any NVARCHAR() entered into it.                            */
/* Example:      BackOffice      =  BackOffice                     */
/*                     INTERFACE SERVER FUNCTION             */



CREATE FUNCTION [dbo].[boaTrim]
(
  @String NVARCHAR(2000))
RETURNS NVARCHAR(2000)
AS
BEGIN
    RETURN
      (SELECT
         Ltrim(Rtrim(@String)))
END


GO
/****** Object:  UserDefinedFunction [dbo].[OAuthHeader]    Script Date: 6/1/2026 8:41:58 AM ******/
SET ANSI_NULLS OFF
GO
SET QUOTED_IDENTIFIER OFF
GO
CREATE FUNCTION [dbo].[OAuthHeader](@endPoint [nvarchar](max), @inputRequestHeaders [nvarchar](max), @requestBody [nvarchar](max), @methodID [nvarchar](max), @ContentType [nvarchar](max))
RETURNS [nvarchar](max) WITH EXECUTE AS CALLER
AS 
EXTERNAL NAME [Syniti_CLR_API].[UserDefinedFunctions].[OAuthHeader]
GO
/****** Object:  UserDefinedFunction [dbo].[Syniti_API]    Script Date: 6/1/2026 8:41:58 AM ******/
SET ANSI_NULLS OFF
GO
SET QUOTED_IDENTIFIER OFF
GO
CREATE FUNCTION [dbo].[Syniti_API](@method [nvarchar](max), @requestHeaders [nvarchar](max), @requestPayload [nvarchar](max), @endPoint [nvarchar](max), @contentType [nvarchar](max))
RETURNS [nvarchar](max) WITH EXECUTE AS CALLER
AS 
EXTERNAL NAME [Syniti_CLR_API].[UserDefinedFunctions].[Syniti_API]
GO
/****** Object:  UserDefinedFunction [dbo].[TransitiveClosureJSONParser_Association]    Script Date: 6/1/2026 8:41:58 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*Carole Popp 2020: Needed for the Association of the different policies
*/
CREATE FUNCTION [dbo].[TransitiveClosureJSONParser_Association] (@AssociationID INT)
RETURNS @ClusterTable TABLE
(
AssociationID INT,ClusterID INT,INTERNALID INT
)
AS
BEGIN

		--DECLARE @AssociationID INT=130
		DECLARE @JSONString NVARCHAR(MAX)=(SELECT TransitiveClosureJSON FROM Association WHERE AssociationID = @AssociationID) 
		DECLARE @JSONLength INT =LEN(@JSONString),
				@IsFound BIT=0,
				@StringPosition1 INT=0,
				@StringPosition2 INT=0,
		
				@ValueString NVARCHAR(MAX)='',
				@SearchStartLocation INT=1,
				@SearchString1 NVARCHAR(3)='":[',
				@SearchString2 NVARCHAR(3)='],"'
		
		DECLARE @ClusterID INT=1
		--DECLARE @ClusterTable TABLE (MatchingPolicy INT,ClusterID INT,INTERNALID INT)
		DECLARE @CMA1 INT=0,
				@CMA2 INT=0,
				@ValueStringLen INT = 0,
				@ValueSearchStartLocation INT =1,
				@Key NVARCHAR(50),
				@WhileUB INT=1

		IF (isnull(@JSONString,'')<>'' AND isnull(@JSONString,'')<>'{}')
		BEGIN
		WHILE(@SearchStartLocation>=@StringPosition1)
			BEGIN
			SELECT @StringPosition1=CHARINDEX(@SearchString1,@JSONString,@SearchStartLocation)
			SELECT @StringPosition2=CHARINDEX(@SearchString2,@JSONString,@SearchStartLocation)

			----PRINT @SearchStartLocation

			----PRINT @StringPosition1
			----PRINT @StringPosition2

			IF(@StringPosition1>0 AND @StringPosition2>0)
			BEGIN
				SELECT @ValueString=SUBSTRING(@JSONString, @StringPosition1+3,@StringPosition2-@StringPosition1-3)
			END

			IF(@StringPosition1>0 AND @StringPosition2=0)
			BEGIN
			SELECT @ValueString=SUBSTRING(@JSONString, @StringPosition1+3,@JSONLength-1-@StringPosition1-3)
			END

			SELECT @SearchStartLocation=@StringPosition2+3

			----PRINT @SearchStartLocation
			--PRINT @ClusterID
			--PRINT @ValueString

			-----------To split the value String

			IF(isnull(@ValueString,'')<>'')
			BEGIN
			SELECT @ValueStringLen=LEN(@ValueString)

			WHILE(@WhileUB=1)
				BEGIN
					SELECT @CMA2=CHARINDEX(',',@ValueString,@CMA1+1)
					--PRINT @CMA2
					--PRINT @CMA1

					IF(@CMA2>0)
					BEGIN
					SELECT @Key=SUBSTRING(@ValueString,@CMA1+1,@CMA2-@CMA1-1)
					END

					IF(@CMA2=0)
					BEGIN
					SELECT @Key=SUBSTRING(@ValueString,@CMA1+1,@ValueStringLen-@CMA1+1)
					SELECT @WhileUB=0
					END

					--PRINT @Key
					--print @clusterid

					SELECT @CMA1=@CMA2
			
					INSERT INTO @ClusterTable (AssociationID,ClusterID,INTERNALID) VALUES (@AssociationID,@ClusterID,@Key) 

				END

				SELECT @WhileUB=1
			END
			SELECT @ClusterID=@ClusterID+1	
			END
	

		END

		RETURN 
END
GO
/****** Object:  UserDefinedFunction [dbo].[TransitiveClosureJSONParser_DeltaComparison]    Script Date: 6/1/2026 8:41:58 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[TransitiveClosureJSONParser_DeltaComparison] ( @zCheckWithinGroup INT, @ParameterID INT)
RETURNS @ClusterTable TABLE
(
ParameterID INT,ClusterID INT,INTERNALID INT
)
AS
BEGIN

		--DECLARE @ParameterID INT=130
		DECLARE @JSONString NVARCHAR(MAX)=(SELECT TransitiveClosureJSON FROM ztMR_Selection WHERE ParameterID = @ParameterID AND zCheckWithinGroup = @zCheckWithinGroup)
		DECLARE @JSONLength INT =LEN(@JSONString),
				@IsFound BIT=0,
				@StringPosition1 INT=0,
				@StringPosition2 INT=0,

				@ValueString NVARCHAR(MAX)='',
				@SearchStartLocation INT=1,
				@SearchString1 NVARCHAR(3)='":[',
				@SearchString2 NVARCHAR(3)='],"'

		DECLARE @ClusterID INT=1
		--DECLARE @ClusterTable TABLE (MatchingPolicy INT,ClusterID INT,INTERNALID INT)
		DECLARE @CMA1 INT=0,
				@CMA2 INT=0,
				@ValueStringLen INT = 0,
				@ValueSearchStartLocation INT =1,
				@Key NVARCHAR(50),
				@WhileUB INT=1

		IF (isnull(@JSONString,'')<>'' AND isnull(@JSONString,'')<>'{}')
		BEGIN
		WHILE(@SearchStartLocation>=@StringPosition1)
			BEGIN
			SELECT @StringPosition1=CHARINDEX(@SearchString1,@JSONString,@SearchStartLocation)
			SELECT @StringPosition2=CHARINDEX(@SearchString2,@JSONString,@SearchStartLocation)

			----PRINT @SearchStartLocation

			----PRINT @StringPosition1
			----PRINT @StringPosition2

			IF(@StringPosition1>0 AND @StringPosition2>0)
			BEGIN
				SELECT @ValueString=SUBSTRING(@JSONString, @StringPosition1+3,@StringPosition2-@StringPosition1-3)
			END

			IF(@StringPosition1>0 AND @StringPosition2=0)
			BEGIN
			SELECT @ValueString=SUBSTRING(@JSONString, @StringPosition1+3,@JSONLength-1-@StringPosition1-3)
			END

			SELECT @SearchStartLocation=@StringPosition2+3

			----PRINT @SearchStartLocation
			--PRINT @ClusterID
			--PRINT @ValueString

			-----------To split the value String

			IF(isnull(@ValueString,'')<>'')
			BEGIN
			SELECT @ValueStringLen=LEN(@ValueString)

			WHILE(@WhileUB=1)
				BEGIN
					SELECT @CMA2=CHARINDEX(',',@ValueString,@CMA1+1)
					--PRINT @CMA2
					--PRINT @CMA1

					IF(@CMA2>0)
					BEGIN
					SELECT @Key=SUBSTRING(@ValueString,@CMA1+1,@CMA2-@CMA1-1)
					END

					IF(@CMA2=0)
					BEGIN
					SELECT @Key=SUBSTRING(@ValueString,@CMA1+1,@ValueStringLen-@CMA1+1)
					SELECT @WhileUB=0
					END

					--PRINT @Key
					--print @clusterid

					SELECT @CMA1=@CMA2

					INSERT INTO @ClusterTable (ParameterID,ClusterID,INTERNALID) VALUES (@ParameterID,@ClusterID,@Key)

				END

				SELECT @WhileUB=1
			END
			SELECT @ClusterID=@ClusterID+1
			END


		END

		RETURN
END

GO
/****** Object:  UserDefinedFunction [dbo].[TransitiveClosureJSONParser_ztGMR_Delta]    Script Date: 6/1/2026 8:41:58 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[TransitiveClosureJSONParser_ztGMR_Delta] ( @zCheckWithinGroup INT)
RETURNS @ClusterTable TABLE
(
ClusterID INT,INTERNALID INT
)
AS
BEGIN

		DECLARE @JSONString NVARCHAR(MAX)=(SELECT TransitiveClosureJSON FROM xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
		DECLARE @JSONLength INT =LEN(@JSONString),
				@IsFound BIT=0,
				@StringPosition1 INT=0,
				@StringPosition2 INT=0,

				@ValueString NVARCHAR(MAX)='',
				@SearchStartLocation INT=1,
				@SearchString1 NVARCHAR(3)='":[',
				@SearchString2 NVARCHAR(3)='],"'

		DECLARE @ClusterID INT=1
		--DECLARE @ClusterTable TABLE (MatchingPolicy INT,ClusterID INT,INTERNALID INT)
		DECLARE @CMA1 INT=0,
				@CMA2 INT=0,
				@ValueStringLen INT = 0,
				@ValueSearchStartLocation INT =1,
				@Key NVARCHAR(50),
				@WhileUB INT=1

		IF (isnull(@JSONString,'')<>'' AND isnull(@JSONString,'')<>'{}')
		BEGIN
		WHILE(@SearchStartLocation>=@StringPosition1)
			BEGIN
			SELECT @StringPosition1=CHARINDEX(@SearchString1,@JSONString,@SearchStartLocation)
			SELECT @StringPosition2=CHARINDEX(@SearchString2,@JSONString,@SearchStartLocation)

			----PRINT @SearchStartLocation

			----PRINT @StringPosition1
			----PRINT @StringPosition2

			IF(@StringPosition1>0 AND @StringPosition2>0)
			BEGIN
				SELECT @ValueString=SUBSTRING(@JSONString, @StringPosition1+3,@StringPosition2-@StringPosition1-3)
			END

			IF(@StringPosition1>0 AND @StringPosition2=0)
			BEGIN
			SELECT @ValueString=SUBSTRING(@JSONString, @StringPosition1+3,@JSONLength-1-@StringPosition1-3)
			END

			SELECT @SearchStartLocation=@StringPosition2+3

			----PRINT @SearchStartLocation
			--PRINT @ClusterID
			--PRINT @ValueString

			-----------To split the value String

			IF(isnull(@ValueString,'')<>'')
			BEGIN
			SELECT @ValueStringLen=LEN(@ValueString)

			WHILE(@WhileUB=1)
				BEGIN
					SELECT @CMA2=CHARINDEX(',',@ValueString,@CMA1+1)
					--PRINT @CMA2
					--PRINT @CMA1

					IF(@CMA2>0)
					BEGIN
					SELECT @Key=SUBSTRING(@ValueString,@CMA1+1,@CMA2-@CMA1-1)
					END

					IF(@CMA2=0)
					BEGIN
					SELECT @Key=SUBSTRING(@ValueString,@CMA1+1,@ValueStringLen-@CMA1+1)
					SELECT @WhileUB=0
					END

					--PRINT @Key
					--print @clusterid

					SELECT @CMA1=@CMA2

					INSERT INTO @ClusterTable (ClusterID,INTERNALID) VALUES (@ClusterID,@Key)

				END

				SELECT @WhileUB=1
			END
			SELECT @ClusterID=@ClusterID+1
			END


		END

		RETURN
END

GO
