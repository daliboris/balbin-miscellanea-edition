xquery version "3.1" encoding "utf-8";

(: TODO: not called by any pipeline. It builds a TEI facsimile list from IIIF manifests (ONB, NKP), probably
   the one-off source of src/data/facsimiles.xml. Kept for now (2026-12-06); document how it was run, or
   remove it, when the facsimile list no longer needs to be regenerated. :)

declare namespace output = "http://www.w3.org/2010/xslt-xquery-serialization";
declare namespace tei = "http://www.tei-c.org/ns/1.0";
						
declare option output:method "xml";
declare option output:indent "yes";

declare variable $pages-map := map {
  'ONB' : map { 
    'from' : 7, 
    'to' : 134,
    'page-number' : function($i) { 
    if($i ge 7 and $i le 10) then ($i - 6) || '*'
    else ($i - 10)
    },
    'file-name' : function($i) { 
      if($i ge 7 and $i le 10) then 
      "pb" || format-integer(($i - 6), '0000') || "_f"
      else "pb" || format-integer(($i - 10), '0000')  
      }
    },
    'NKP' : map {
    'from' : 1, 
    'to' : 128,
    'page-number' : function($i) { 
    if($i ge 1 and $i le 4) then ($i - 0) || '*'
    else ($i - 4)
    },
    'file-name' : function($i) { 
      if($i ge 1 and $i le 4) then 
      "pb" || format-integer(($i - 0), '0000') || "_f" 
      else "pb" || format-integer(($i - 4), '0000') 
      }
    }
  };

declare variable $volume := "misc.dec-2.lib-1";

declare function local:get-facsimile-onb ($iiif as map(*) ) as element(tei:facsimile)
{ 

  let $institution := "ONB"
  let $url-prefix := "https://api.onb.ac.at/iiif/image/v3/"
  let $url-suffix := ""
  let $manifest := $iiif('id')
  let $graphics :=
  for $pages at $i in array:flatten($iiif?('items'))
  
  return
  if($i ge $pages-map?($institution)?from and $i le $pages-map?($institution)?to) then
    (: let $label := array:flatten($pages?label?none)[1] :)
    let $page-number := $pages-map?($institution)?page-number($i)
    let $file-name := $pages-map?($institution)?file-name($i)
    let $file-id := string-join((lower-case($institution), $volume, $file-name), ".")
    for $page in array:flatten($pages('items'))
    let $online-url := xs:anyURI(array:flatten($page('items'))?body?id)
    let $service := array:flatten(array:flatten($page('items'))?body?service)
    (: let $online-url := xs:anyURI(array:flatten($service?id)) :)
    let $online-source :=xs:anyURI(array:flatten($service?id))
    let $online-id := replace($online-source, $url-prefix, "")
    let $local-url := local:get-local-file-path($institution, $volume, $file-name)
    return (<surface xml:id="srf.{$file-id}" xmlns="http://www.tei-c.org/ns/1.0" n="{$page-number}"> {local:get-graphics($file-id, $online-id, $online-url, $online-source, $local-url, $pages )}
    </surface>)
  else ()
  
  return 
    <facsimile corresp="{$manifest}" xmlns="http://www.tei-c.org/ns/1.0" n="{$institution}">{$graphics}</facsimile>

}; 
declare function local:get-graphics($file-id as xs:string, $online-id as xs:string, $online-url as xs:anyURI, $online-source as xs:anyURI, $local-url as xs:anyURI, $height-and-width) as element(tei:graphic)* {
  <graphic n="{$online-id}" xml:id="grph.onl.{$file-id}" xmlns="http://www.tei-c.org/ns/1.0" url="{$online-url}" corresp="{$online-source}" width="{$height-and-width?width}px" height="{$height-and-width?height}px" type="online" />,
  <graphic xml:id="grph.loc.{$file-id}" xmlns="http://www.tei-c.org/ns/1.0" source="{$online-url}" corresp="{$online-source}" url="{$local-url}" width="{$height-and-width?width}px" height="{$height-and-width?height}px" type="local" />
}; 
declare function local:get-local-file-path ($institution as xs:string, $volume as xs:string, $label as xs:string) as xs:anyURI 
{ 
  let $local-url := xs:anyURI("resources/facsimiles/" || $volume || "/"  || lower-case($institution) ||  "/" || $volume || "." || $label || ".jpg")
  return $local-url
}; 

declare function local:get-facsimile-nkp ($iiif as map(*) ) as element(tei:facsimile) {
let $institution := "NKP"
let $url-prefix := "https://imagines.manuscriptorium.com/loris/"
let $url-suffix := "/full/full/0/default.jpg"
let $manifest := $iiif('@id')
let $graphics := 
let $pages := array:flatten(array:flatten( $iiif?sequences )?canvases)
for $page at $i in $pages 
  return 
    if($i ge $pages-map?($institution)?from and $i le $pages-map?($institution)?to) then
    
    let $page-number := $pages-map?($institution)?page-number($i)
    let $file-name := $pages-map?($institution)?file-name($i)
    let $file-id := string-join((lower-case($institution), $volume, $file-name), ".")
    let $images := array:flatten($page?images)
    for $image in $images
      let $online-url := xs:anyURI($image?resource('@id'))
      let $online-source := xs:anyURI($image?resource?service('@id'))
      let $online-id := replace($online-source, $url-prefix, "")
      let $local-url := local:get-local-file-path($institution, $volume, $file-name)
    return (<surface  xml:id="srf.{$file-id}" xmlns="http://www.tei-c.org/ns/1.0" n="{$page-number}">
    {local:get-graphics($file-id, $online-id, $online-url, $online-source, $local-url, $page )}
    </surface>)
  else ()
  
  
return 
    <facsimile corresp="{$manifest}" xmlns="http://www.tei-c.org/ns/1.0" n="{$institution}">{$graphics}</facsimile>
};

declare function local:get-facsimile($iiif as map(*)) as element(tei:facsimile)? {
  if(starts-with($iiif?id, 'https://api.onb.ac.at')) then
  local:get-facsimile-onb($iiif)
  else if(starts-with($iiif('@id'), 'https://collectiones.manuscriptorium.com')) then
  local:get-facsimile-nkp($iiif)
  else ()
};

<TEI xmlns="http://www.tei-c.org/ns/1.0">
  <teiHeader>
    <fileDesc>
      <titleStmt>
        <title>List of available facsimiles</title>
      </titleStmt>
      <publicationStmt>
        <p></p>
      </publicationStmt>
      <sourceDesc>
        <p>List of facsimiles available on-line and off-line. Generated from IIIF data.</p>
      </sourceDesc>
    </fileDesc>
  </teiHeader>
  <facsimile xmlns="http://www.tei-c.org/ns/1.0">{
local:get-facsimile (json-doc('file:/V:/Projekty/Github/Daliboris/balbin-miscellanea/translations/balbin-miscellanea-translations/src/data/ONB_1066B32A_IIIF.json')),
local:get-facsimile (json-doc('file:/V:/Projekty/Github/Daliboris/balbin-miscellanea/translations/balbin-miscellanea-translations/src/data/NKP_22-C-000021_IIIF.json'))
}</facsimile>
</TEI>
