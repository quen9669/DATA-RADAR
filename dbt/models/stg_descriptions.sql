-- Descriptions that mention an amount and a currency (legacy offers, then those collected since phase 3): the only ones salary.py needs to read.
select * from (select cast(offre_id as varchar) as offer_id, source_id, description_nettoyee as description from {{ legacy('core/offre_source') }} where offre_id is not null
    union all select offer_id, source_id, description from {{ ref('postings') }})
where regexp_matches(description, '(?i)(chf|€|eur|fr\.).{0,40}\d|\d.{0,40}(chf|€|eur)')
