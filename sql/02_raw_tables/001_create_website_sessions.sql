USE [ecommerce_analytics]
GO

CREATE TABLE [raw].[website_sessions](
	[website_session_id] [int] NULL,
	[created_at] [datetime2](7) NULL,
	[user_id] [int] NULL,
	[is_repeat_session] [tinyint] NULL,
	[utm_source] [varchar](50) NULL,
	[utm_campaign] [varchar](50) NULL,
	[utm_content] [varchar](50) NULL,
	[device_type] [varchar](50) NULL,
	[http_referer] [varchar](50) NULL
) ON [PRIMARY]
GO


