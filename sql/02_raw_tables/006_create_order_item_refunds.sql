USE [ecommerce_analytics]
GO

CREATE TABLE [raw].[order_item_refunds](
	[order_item_refund_id] [int] NULL,
	[created_at] [datetime2](7) NULL,
	[order_item_id] [int] NULL,
	[order_id] [int] NULL,
	[refund_amount_usd] [decimal](18, 10) NULL
) ON [PRIMARY]
GO


