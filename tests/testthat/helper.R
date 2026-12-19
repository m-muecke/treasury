mock_feed = function(dates = character()) {
  entries = sprintf(
    "<entry><content type=\"application/xml\"><m:properties>
       <d:NEW_DATE>%sT00:00:00</d:NEW_DATE>
       <d:BC_1MONTH>0.04</d:BC_1MONTH>
     </m:properties></content></entry>",
    dates
  )
  httr2::response(
    status_code = 200L,
    headers = list(`content-type` = "application/xml"),
    body = charToRaw(sprintf(
      '<feed xmlns="http://www.w3.org/2005/Atom"
             xmlns:d="http://schemas.microsoft.com/ado/2007/08/dataservices"
             xmlns:m="http://schemas.microsoft.com/ado/2007/08/dataservices/metadata">
         <updated>2026-11-24T09:00:00Z</updated>
         %s
       </feed>',
      paste(entries, collapse = "")
    ))
  )
}
