USE [ecommerce_analytics]
GO

CREATE TABLE [raw].[order_items](
	[order_item_id] [int] NULL,
	[created_at] [datetime2](7) NULL,
	[order_id] [int] NULL,
	[product_id] [int] NULL,
	[is_primary_item] [tinyint] NULL,
	[price_usd] [decimal](18, 10) NULL,
	[cogs_usd] [decimal](18, 10) NULL
) ON [PRIMARY]
GO


