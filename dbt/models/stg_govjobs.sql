-- GovJobs (LU, État): the detail page is plain HTML (label/value list, then free text); the pay is a salary group, never an amount. Published date = date in the URL when it has one.
with page as (
    select 'govjobs' as source_id, * from {{ raw('govjobs') }} union all select 'govjobs_fp', * from {{ raw('govjobs_fp') }}
), f as (
    select *, coalesce(json_extract_string(try_cast(body as json), '$.data.rawHtml'), body) as html from page where item_id like '%/' || case source_id when 'govjobs' then 'salaries' else 'postes-vacants' end || '/%/20%.html'
)
select
    source_id,
    regexp_extract(item_id, '/(?:salaries|postes-vacants)/(.+)\.html', 1) as source_item_id,  -- the path: some offers have no numeric id
    trim(regexp_extract(html, '(?s)<h1>(.*?)</h1>', 1)) as title,
    coalesce(nullif(trim(regexp_extract(html, '(?s)<span>\s*Administration/Organisme\s*</span>\s*<b>(.*?)</b>', 1)), ''), trim(regexp_extract(html, '(?s)<span>\s*Ministère\s*</span>\s*<b>(.*?)</b>', 1))) as company,
    'LU' as country,
    trim(regexp_extract(html, '(?s)<span>\s*Lieu\s*</span>\s*<b>(.*?)</b>', 1)) as city,
    try_strptime(regexp_extract(item_id, '/(\d{8})-', 1), '%Y%m%d')::date as published_on,
    regexp_replace(regexp_extract(html, '(?s)<div class="page-text">(.*?)</article>', 1), '<[^>]+>', ' ', 'g') as description,
    item_id as url,
    first_seen, last_seen
from f
