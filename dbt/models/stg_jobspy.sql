-- Luxembourg ads read by JobSpy (Indeed, LinkedIn): one row per ad; the salary fields are structured. Bodies of other methods (pages) are skipped.
{% set sources = ['indeed_lu', 'linkedin_lu'] %}
with ad as (
    {% for s in sources %}select '{{ s }}' as source_id, item_id, first_seen, last_seen, try_cast(body as json) as j from {{ raw(s) }}{{ ' union all ' if not loop.last }}{% endfor %}
)
select
    source_id,
    item_id as source_item_id,
    json_extract_string(j, '$.title') as title,
    json_extract_string(j, '$.company') as company,
    'LU' as country,
    json_extract_string(j, '$.location') as city,
    try_cast(left(json_extract_string(j, '$.date_posted'), 10) as date) as published_on,
    coalesce(json_extract_string(j, '$.description'), regexp_replace(regexp_extract(json_extract_string(j, '$.description_html'), '(?s)show-more-less-html__markup[^>]*>(.*?)</div>', 1), '<[^>]+>', ' ', 'g')) as description,
    json_extract_string(j, '$.job_url') as url,
    case json_extract_string(j, '$.interval') when 'yearly' then try_cast(json_extract_string(j, '$.min_amount') as double)
        when 'monthly' then try_cast(json_extract_string(j, '$.min_amount') as double) * 12 end as salary_min,
    case json_extract_string(j, '$.interval') when 'yearly' then coalesce(try_cast(json_extract_string(j, '$.max_amount') as double), try_cast(json_extract_string(j, '$.min_amount') as double))
        when 'monthly' then coalesce(try_cast(json_extract_string(j, '$.max_amount') as double), try_cast(json_extract_string(j, '$.min_amount') as double)) * 12 end as salary_max,
    upper(json_extract_string(j, '$.currency')) as salary_currency,
    first_seen,
    last_seen
from ad where json_extract_string(j, '$.job_url') is not null
