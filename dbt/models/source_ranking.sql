-- Sources ranked by distinct offers carrying an employer salary: legacy offers, then those collected since phase 3.
with o as (
    select os.source_id, os.offre_id::varchar as offer_id, x.has_salary
    from {{ legacy('core/offre_source') }} os join {{ ref('offers') }} x on x.offer_id = os.offre_id
    union all
    select source_id, offer_id, offer_id in (select offer_id from {{ ref('salaries') }}) from {{ ref('postings') }}
)
select
    row_number() over (order by count(distinct offer_id) filter (where has_salary) desc, source_id) as rank,
    source_id,
    count(distinct offer_id) as offers,
    count(distinct offer_id) filter (where has_salary) as offers_with_salary,
    round(100.0 * offers_with_salary / offers, 2) as salary_pct
from o
group by source_id
