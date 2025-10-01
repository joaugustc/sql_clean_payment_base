-- estruturando uma nova base conforme os erros na fonte de dados trabalhada
-- base de dados: https://www.kaggle.com/datasets/alfarisbachmid/dirty-financial-transactions-dataset?select=dirty_financial_transactions.csv

;with cleaned as (
    select
        transaction_id,
        transaction_date,
        customer_id,
        case 
            when lower(payment_method) like '%credit%' then 'CreditCard'
            when lower(payment_method) like '%pay%'    then 'PayPal'
            else 'Cash'
        end as payment_method_updated,
        case 
            when lower(transaction_status) like '%complete%' then 'Completed'
            else 'Pending'
        end as transaction_status_updated,
        round(abs(try_cast(replace(price, ',', '.') as float)),2) as price_updated,
		abs(try_cast(replace(quantity, ',', '.') as float)) as quantity_updated
    from dbo.dirty_financial_transactions
    where 
        nullif(transaction_date, '') is not null and
        nullif(customer_id, '') is not null and
        nullif(product_name, '') is not null and
        nullif(quantity, '') is not null and
        nullif(transaction_id, '') is not null and
        nullif(transaction_status, '') is not null and
        nullif(price, '') is not null and
        nullif(payment_method, '') is not null
        and try_cast(replace(price, ',', '.') as float) is not null
        and try_cast(replace(quantity, ',', '.') as float) is not null
)

select *
into dbo.cleaned_financial_transactions
from cleaned;

-- acompanhamento de métricas de pagamentos

-- conversão por valor

select
    payment_method_updated,
    
    round(sum(case when transaction_status_updated = 'Completed' then price_updated * quantity_updated else 0 end), 2) as total_value_converted,
    
    round(sum(price_updated * quantity_updated), 2) as total_value,
    
    round((sum(case when transaction_status_updated = 'Completed' then price_updated * quantity_updated else 0 end) / sum(price_updated * quantity_updated)) * 100, 2) as conversao_percentual

from dbo.cleaned_financial_transactions
group by payment_method_updated
order by conversao_percentual desc;

-- share de valor de payment method

select
    payment_method_updated,
    round(sum(price_updated * quantity_updated), 2) as total_value,
    round((sum(price_updated * quantity_updated) / sum(sum(price_updated * quantity_updated)) over ()) * 100, 2) as share_percentual
from dbo.cleaned_financial_transactions
group by payment_method_updated
order by share_percentual desc;

-- share de valor de status

select
    transaction_status_updated,
    round(sum(price_updated * quantity_updated), 2) as total_value,
    round((sum(price_updated * quantity_updated) / sum(sum(price_updated * quantity_updated)) over ()) * 100, 2) as share_percentual
from dbo.cleaned_financial_transactions
group by transaction_status_updated
order by share_percentual desc;