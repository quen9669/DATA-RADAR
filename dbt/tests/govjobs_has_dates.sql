-- Every GovJobs offer must carry a publication date and an application deadline (returns the offenders).
select offer_id from {{ ref('postings') }} where source_id like 'govjobs%' and (published_on is null or valid_through is null)
