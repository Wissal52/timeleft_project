{{ config(materialized='view') }}

with feedback_extracted as (
    select
        event_id,
        document_id,
        operation,
        cast(timestamp as timestamp) as feedback_timestamp,
        
        -- Extract all ratings from JSON
        safe_cast(json_extract_scalar(data, '$.data.choiceRestaurant') as int64) as restaurant_rating,
        safe_cast(json_extract_scalar(data, '$.data.food') as int64) as food_rating,
        safe_cast(json_extract_scalar(data, '$.data.services') as int64) as service_rating,
        safe_cast(json_extract_scalar(data, '$.data.recommend') as int64) as recommend_rating,
        json_extract_scalar(data, '$.data.lastDrink') as last_drink_rating,
        
        -- Extract IDs and paths
        json_extract_scalar(data, '$.data.restaurant') as restaurant_path,
        json_extract_scalar(data, '$.data.event') as event_path,
        json_extract_scalar(data, '$.data.user') as user_path,
        json_extract_scalar(data, '$.data.table') as table_path,
        -- Keep original JSON for reference
        data as original_data,
        old_data as original_old_data,
        
    from {{ source('timeleft', 'feedback_changelog') }} 
    where operation is not null
      and data is not null
)

select 
    event_id,
    document_id,
    operation,
    feedback_timestamp,
    date(feedback_timestamp) as feedback_date,
    
    -- Cleaned ratings (1-5 scale)
    case 
        when restaurant_rating between 1 and 5 then restaurant_rating
        else null 
    end as restaurant_rating,
    case 
        when food_rating between 1 and 5 then food_rating
        else null 
    end as food_rating,
    case 
        when service_rating between 1 and 5 then service_rating
        else null 
    end as service_rating,
    case 
        when recommend_rating between 1 and 5 then recommend_rating
        else null 
    end as recommend_rating,
    case 
        when last_drink_rating in ('1', '2', '3', '4', '5') 
        then safe_cast(last_drink_rating as int64)
        else null 
    end as last_drink_rating,
    
    -- Clean extracted IDs
    case 
        when restaurant_path like 'restaurant/%' 
        then substr(restaurant_path, length('restaurant/') + 1)
        else restaurant_path
    end as restaurant_id,
    
    case 
        when event_path like 'event/%' 
        then substr(event_path, length('event/') + 1)
        else event_path
    end as feedback_event_id,
    
    case 
        when user_path like 'user/%' 
        then substr(user_path, length('user/') + 1)
        else user_path
    end as user_id,
    
    case 
        when table_path like 'table/%' 
        then substr(table_path, length('table/') + 1)
        else table_path
    end as table_id,

    -- Additional fields
    original_data,
    original_old_data


from feedback_extracted
where operation = 'CREATE'
  and (restaurant_rating is not null 
       or food_rating is not null 
       or service_rating is not null 
       or recommend_rating is not null)