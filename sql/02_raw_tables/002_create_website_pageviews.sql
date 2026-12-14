USE [ecommerce_analytics]
GO

CREATE TABLE [raw].[website_pageviews](
	[website_pageview_id] [int] NULL,
	[created_at] [datetime2](7) NULL,
	[website_session_id] [int] NULL,
	[pageview_url] [varchar](50) NULL
) ON [PRIMARY]
GO


