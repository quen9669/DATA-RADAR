-- Offers whose page answered 404 or 410 (radar.py retire): the day of the first such answer. Matches a posting by its url (page sources) or its source_item_id (API sources).
select item_id as url, min(first_seen)::date as closed_on from {{ raw('*', true) }} group by 1
