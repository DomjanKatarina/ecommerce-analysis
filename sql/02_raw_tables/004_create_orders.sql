USE [ecommerce_analytics]
GO

CREATE TABLE [raw].[orders](
	[order_id] [int] NULL,
	[created_at] [datetime2](7) NULL,
	[website_session_id] [int] NULL,
	[user_id] [int] NULL,
	[primary_product_id] [int] NULL,
	[items_purchased] [tinyint] NULL,
	[price_usd] [decimal](18, 10) NULL,
	[cogs_usd] [decimal](18, 10) NULL
) ON [PRIMARY]
GO


