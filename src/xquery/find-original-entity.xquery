xquery version "3.1" encoding "utf-8";

declare variable $redacted as element(root) external := doc("../../../local/edition/text/output/open-refine/miscellanea-decas-ii-liber-i-08-10.xml")/root;
declare variable $original as element(root) external := doc("../../../local/edition/text/output/open-refine/miscellanea-decas-ii-liber-i-08-15.xml")/root; 
declare variable $types as xs:string* external := ('noble-houses', 'persons', 'places', 'organizations');
declare variable $items-window-size as xs:integer external := 5; 

declare function local:find-all() as element()* 
{ 
 for $type in $types
 return local:find-type($type) 
};

declare function local:find-type($type as xs:string) as element() 
{ 
let $original-item := $original/*[name()= $type]
return
element {$type} { 
 let $checked-items := for $item at $position in $redacted/*[name()= $type]/item
  return local:find-item($item, $position, $original-item)
 let $checked-items := local:find-unpaired($checked-items, $original-item)
 return $checked-items
 }
}; 

declare function local:find-unpaired($checked-items as element()*, $original-item as element()?) as element()* 
{ 

 let $found-original-ids := $checked-items/@old-id
 let $redacted-ids := $checked-items/@id
 let $original-ids := $original//item/id/data()
 let $not-found-ids := $original-ids[not(. = $found-original-ids)]
 let $not-found-original := $original//item[id[. = $not-found-ids]]
 for $item in $checked-items 
  return if($item[self::paired]) then $item
  else local:find-item($item/item, $not-found-original)
 }; 

declare function local:find-item($item as element(item), $position as xs:integer, $original-item as element()?)as element() 
{ 
  let $positions := for $position in($position - $items-window-size to $position + $items-window-size) return $position
  let $id := $item/id
  let $original := $item/original
  let $context := $item/context
  let $wikidata := $item/wikidata
  
  let $found := $original-item/item[position() = $positions][./original = $original]
  return
  if (exists($found)) then <paired id="{$id}" old-id="{$found[1]/id}">{$item, $found}</paired>
  else local:find-item($item, $original-item/item[position() = $positions]) 
  
 };
 
 declare function local:find-item($item as element(item), $original-items as element(item)*) as element() {
  let $source-tokens := tokenize($item/context)[string-length(.) gt 1 ]
  let $treshold := ((count($source-tokens) * 3) div 4)
  
  let $item-measures := map {"tokens" : $source-tokens, "count" : count($source-tokens), "threshold" : $treshold}
  
  let $original-measures := for $orig-item in $original-items
   let $tokens := tokenize($orig-item/context)[string-length(.) gt 1 ]
   let $similarity := count( $source-tokens[. = $tokens])
   where $similarity ge $treshold
   order by $similarity
   return map {"id" : $orig-item/id, "tokens" : $tokens, "count" : count($tokens), "similarity" : $similarity, "item" : $orig-item}
  
  let $found := $original-measures[1]
  return if(exists($found)) then
    <paired id="{$item/id}" old-id="{$found?id}" treshold="{$treshold}" similarity="{$found?similarity}">{$item, $found?item}</paired>
  else <unpaired id="{$item/id}" tokens="{$item-measures?count}" treshold="{$treshold}">{$item}</unpaired>
};

<root>
{local:find-all()}
</root>