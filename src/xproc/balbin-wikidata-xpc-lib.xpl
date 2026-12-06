<p:library  xmlns:p="http://www.w3.org/ns/xproc" 
 xmlns:xs="http://www.w3.org/2001/XMLSchema" 
 xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
 xmlns:array = "http://www.w3.org/2005/xpath-functions/array" 
 xmlns:xhtml="http://www.w3.org/1999/xhtml"
 xmlns:c="http://www.w3.org/ns/xproc-step"
 xmlns:xlog="https://www.daliboris.cz/ns/xproc/logging/1.0"
 version="3.1">

 <p:import href="../includes/log-xpc-lib/src/xproc/log-xpc-lib.xpl" />

 <p:documentation>
  <xhtml:section xml:lang="en">
   <xhtml:h1>Wikidata and the registers of entities</xhtml:h1>
   <xhtml:p>Steps for the entities annotated in OpenRefine: downloading the Wikidata records (<xhtml:code>bne:get-wikidata</xhtml:code>) and converting them to TEI (<xhtml:code>bne:wikidata-to-tei</xhtml:code>), collecting the rows of the OpenRefine exports with their keys (<xhtml:code>bne:collect-open-refine-items</xhtml:code>), TEI entities for rows without a Wikidata record (<xhtml:code>bne:make-local-entities</xhtml:code>), inserting the keys into the edition (<xhtml:code>bne:insert-wikidata-to-edition</xhtml:code>) and carrying them over to a newer version of the edition (<xhtml:code>bne:map-entity-ids</xhtml:code>, <xhtml:code>bne:insert-keys-from-maps</xhtml:code>). Used by <xhtml:code>src/run/balbin-insert-wikidata.xpl</xhtml:code>, <xhtml:code>src/run/balbin-transfer-wikidata.xpl</xhtml:code> and <xhtml:code>src/run/balbin-openrefine-to-tei.xpl</xhtml:code>.</xhtml:p>
  </xhtml:section>
  <xhtml:section xml:lang="cs">
   <xhtml:h1>Wikidata a rejstříky entit</xhtml:h1>
   <xhtml:p>Kroky pro entity anotované v OpenRefine: stažení záznamů z Wikidat (<xhtml:code>bne:get-wikidata</xhtml:code>) a jejich převod do TEI (<xhtml:code>bne:wikidata-to-tei</xhtml:code>), shromáždění řádků exportů z OpenRefine s klíči (<xhtml:code>bne:collect-open-refine-items</xhtml:code>), entity TEI pro řádky bez záznamu ve Wikidatech (<xhtml:code>bne:make-local-entities</xhtml:code>), vložení klíčů do edice (<xhtml:code>bne:insert-wikidata-to-edition</xhtml:code>) a jejich přenos do novější verze edice (<xhtml:code>bne:map-entity-ids</xhtml:code>, <xhtml:code>bne:insert-keys-from-maps</xhtml:code>). Používají je <xhtml:code>src/run/balbin-insert-wikidata.xpl</xhtml:code>, <xhtml:code>src/run/balbin-transfer-wikidata.xpl</xhtml:code> a <xhtml:code>src/run/balbin-openrefine-to-tei.xpl</xhtml:code>.</xhtml:p>
  </xhtml:section>
 </p:documentation>
 
 <!-- 
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="bne:get-wikidata" name="getting-wikidata">
  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2>Get Wikidata</xhtml:h2>
    <xhtml:p>For the rows of an OpenRefine export (JSON on the source port, array <xhtml:code>rows</xhtml:code>) with a <xhtml:code>WikidataID</xhtml:code> downloads the Wikidata record as JSON into <xhtml:code>{main-output-directory}/json</xhtml:code> and stores it as XML in <xhtml:code>{main-output-directory}/xml</xhtml:code>; files that already exist are not downloaded again. Returns the list of distinct items (<xhtml:code>bne:items</xhtml:code>).</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>Získat Wikidata</xhtml:h2>
    <xhtml:p>Pro řádky exportu z OpenRefine (JSON na vstupu, pole <xhtml:code>rows</xhtml:code>) s hodnotou <xhtml:code>WikidataID</xhtml:code> stáhne záznam z Wikidat ve formátu JSON do <xhtml:code>{main-output-directory}/json</xhtml:code> a uloží jej jako XML do <xhtml:code>{main-output-directory}/xml</xhtml:code>; existující soubory se znovu nestahují. Na výstupu je seznam různých položek (<xhtml:code>bne:items</xhtml:code>).</xhtml:p>
   </xhtml:section>
  </p:documentation>
  
  <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input  port="source" primary="true" />
  
  <!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
  <p:output port="result" primary="true" />
  
  <!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
  <p:option name="debug-path" as="xs:anyURI?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />
  
  <p:option name="main-output-directory" as="xs:anyURI" required="true" />
  
  
  <!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
  <p:variable name="debug" as="xs:boolean" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" as="xs:anyURI?" select="if(empty($debug-path)) 
   then () 
   else p:urify($debug-path, $base-uri)" />
  
  
  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
 
 <p:for-each>
  <p:with-input select="for $item in array:flatten(.('rows')) return $item"/>
  <p:variable name="id" select=".?ID" />
  <p:variable name="entity-type" select="if(starts-with($id, 'noble.')) 
    then 'noble' 
    else if(starts-with($id, 'per.')) 
    then 'person' 
    else if(starts-with($id, 'plc.'))
    then 'place'
    else if(starts-with($id, 'org.'))
    then 'organization'
    else 'unkwnown'
    "></p:variable>
  <p:variable name="wikidata-id" select=".?WikidataID" />
  <p:variable name="url" select="'https://www.wikidata.org/wiki/Special:EntityData/' || $wikidata-id || '.json'" />
  <p:variable name="json" select="p:urify( $main-output-directory || '/json/'|| $wikidata-id || '.json', $base-uri)" />
  <p:variable name="xml" select="p:urify( $main-output-directory || '/xml/'|| $wikidata-id || '.xml', $base-uri)" />
  <p:identity>
   <p:with-input port="source"><bne:item wikidata-id="{$wikidata-id}" entity-type="{$entity-type}" json-uri="{$json}" xml-uri="{$xml}">{$url}</bne:item></p:with-input>
  </p:identity>
 </p:for-each>
  <p:wrap-sequence wrapper="bne:items" />
  <p:filter select="//bne:item[not(@wikidata-id = preceding-sibling::bne:item/@wikidata-id)]" />
  <p:wrap-sequence wrapper="bne:items" />
  <p:add-attribute attribute-name="count" attribute-value="{count(/*/*)}" name="wikidata-items" />
 
 <p:for-each use-when="true()">
  <p:with-input select="//bne:item"/>
  <p:variable name="item" select="/bne:item" />
  <p:variable name="json-uri" select="$item/@json-uri" />
  <p:variable name="xml-uri" select="$item/@xml-uri" />
  <p:if test="$item/@wikidata-id != '' and not(unparsed-text-available($json-uri))">
   <p:http-request href="{$item/.}" headers="map {'User-Agent' : 'Wikidata-to-TEI/0.5 (https://github.com/daliboris/balbin-miscellanea-edition/; boris@daliboris.cz) xproc/3.1' }"  parameters="map {'override-content-type' : 'application/json'}" />
   <p:store href="{$json-uri}" message="storig to: {$json-uri}" serialization="map {'indent' : true()}" />   
  </p:if>
  <p:if test="$item/@wikidata-id != '' and not(doc-available($xml-uri))">
   <p:load href="{$json-uri}" />
   <p:cast-content-type content-type="application/xml" />
   <p:add-attribute attribute-name="entity-type" attribute-value="{$item/@entity-type}" />
   <p:store href="{$xml-uri}" message="storig to: {$xml-uri}" serialization="map {'indent' : true()}" />
  </p:if>
 </p:for-each>
  
  <p:identity>
   <p:with-input pipe="@wikidata-items" />
  </p:identity>
  
 </p:declare-step>
 
 
<!-- 
  ×××××××××××××××××××××××××××
  ×××××  PIPELINE STEP  ×××××
  ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="bne:wikidata-to-tei">
  
  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2>Wikidata record to TEI</xhtml:h2>
    <xhtml:p>Converts a Wikidata record (XML from <xhtml:code>bne:get-wikidata</xhtml:code>) to a TEI entity (<xhtml:code>wikidata-xml-to-tei.xsl</xhtml:code>) and puts its elements into the order required by TEI (<xhtml:code>tei-fix-element-order.xsl</xhtml:code>).</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>Záznam z Wikidat do TEI</xhtml:h2>
    <xhtml:p>Převede záznam z Wikidat (XML z kroku <xhtml:code>bne:get-wikidata</xhtml:code>) na entitu TEI (<xhtml:code>wikidata-xml-to-tei.xsl</xhtml:code>) a seřadí její elementy v pořadí, které vyžaduje TEI (<xhtml:code>tei-fix-element-order.xsl</xhtml:code>).</xhtml:p>
   </xhtml:section>
  </p:documentation>
  
  <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input port="source" primary="true" />
  
  <!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
  <p:output port="result" primary="true"  />
  
  <!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
  <p:option name="debug-path" select="()" as="xs:string?" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
  
  <!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
  <p:variable name="debug" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" select="if(exists($debug-path)) then p:urify($debug-path, $base-uri) else ()" />
  
  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/wikidata/wikidata-xml-to-tei.xsl" />
  </p:xslt>
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/wikidata/tei-fix-element-order.xsl" />
  </p:xslt>
  
  <p:identity />

 </p:declare-step>


 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="bne:collect-open-refine-items">

  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2>Collect the rows of the OpenRefine exports and assign keys</xhtml:h2>
    <xhtml:p>For every <xhtml:code>bne:range</xhtml:code> of the configuration on the source port
     (<xhtml:code>src/data/wikidata-insertion.xml</xhtml:code>) lists the OpenRefine JSON exports in
     <xhtml:code>@exports-directory</xhtml:code> whose names match <xhtml:code>range/@exports</xhtml:code>, turns
     their rows into <xhtml:code>bne:item</xhtml:code>s (<xhtml:code>open-refine-json-to-items.xsl</xhtml:code>;
     each <xhtml:code>bne:export</xhtml:code> carries the <xhtml:code>@range</xhtml:code>) and assigns a key to
     every row: <xhtml:code>wikidata-Q…</xhtml:code> from the <xhtml:code>WikidataID</xhtml:code>, otherwise a
     local key <xhtml:code>balbin-&lt;type&gt;-&lt;slug&gt;</xhtml:code>
     (<xhtml:code>open-refine-assign-local-keys.xsl</xhtml:code>). The local keys are assigned over all ranges
     at once, so the edition and the registers get the same keys whichever range is processed.</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>Shromáždění řádků exportů z OpenRefine a přiřazení klíčů</xhtml:h2>
    <xhtml:p>Pro každý <xhtml:code>bne:range</xhtml:code> konfigurace na vstupu
     (<xhtml:code>src/data/wikidata-insertion.xml</xhtml:code>) vypíše exporty JSON z OpenRefine ve složce
     <xhtml:code>@exports-directory</xhtml:code>, jejichž název odpovídá <xhtml:code>range/@exports</xhtml:code>,
     převede jejich řádky na položky <xhtml:code>bne:item</xhtml:code>
     (<xhtml:code>open-refine-json-to-items.xsl</xhtml:code>; každý <xhtml:code>bne:export</xhtml:code> nese
     <xhtml:code>@range</xhtml:code>) a každému řádku přiřadí klíč: <xhtml:code>wikidata-Q…</xhtml:code> podle
     <xhtml:code>WikidataID</xhtml:code>, jinak lokální klíč <xhtml:code>balbin-&lt;typ&gt;-&lt;slug&gt;</xhtml:code>
     (<xhtml:code>open-refine-assign-local-keys.xsl</xhtml:code>). Lokální klíče se přidělují najednou pro
     všechny rozsahy, takže edice i rejstříky dostanou stejné klíče bez ohledu na to, který rozsah se
     zpracovává.</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <p:input port="source" primary="true" />
  <p:output port="result" primary="true" />

  <p:option name="debug-path" select="()" as="xs:string?" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>

  <p:variable name="debug" select="$debug-path || '' ne ''" />
  <p:variable name="output-debug-path" select="if($debug) then $debug-path || '/collect-open-refine-items' else ''" />
  <p:variable name="exports-directory" select="resolve-uri(/bne:ranges/@exports-directory, base-uri(/bne:ranges))" />

  <p:for-each>
   <p:with-input select="/bne:ranges/bne:range" />
   <p:variable name="range" select="/bne:range" />
   <p:directory-list path="{$exports-directory}">
    <p:with-option name="include-filter" select="string($range/@exports)" />
   </p:directory-list>
   <p:add-attribute attribute-name="range" attribute-value="{$range/@id}" />
   <p:label-elements match="c:file" attribute="full-path" label="./@name" />
   <p:make-absolute-uris match="@full-path" />
  </p:for-each>
  <p:wrap-sequence wrapper="bne:directories" />
  <xlog:store output-directory="{$output-debug-path}" file-name="directories.xml" base-uri="{$base-uri}" debug="{$debug}" />

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/open-refine/open-refine-json-to-items.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$output-debug-path}" file-name="items.xml" base-uri="{$base-uri}" debug="{$debug}" step="0" />

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/open-refine/open-refine-assign-local-keys.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$output-debug-path}" file-name="items.xml" base-uri="{$base-uri}" debug="{$debug}" step="5" />

 </p:declare-step>


 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="bne:make-local-entities">

  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2>Make TEI entities for rows without a Wikidata record</xhtml:h2>
    <xhtml:p>From the items on the source port (<xhtml:code>bne:collect-open-refine-items</xhtml:code>) makes one
     TEI entity (<xhtml:code>tei:person</xhtml:code>, <xhtml:code>tei:personGrp</xhtml:code>,
     <xhtml:code>tei:place</xhtml:code>, <xhtml:code>tei:org</xhtml:code>) for every local key
     (<xhtml:code>local-entities-to-tei.xsl</xhtml:code>). The result port is a sequence of documents, one entity
     each, like the Wikidata entities that <xhtml:code>bne:make-register</xhtml:code> takes.</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>Vytvoření entit TEI pro řádky bez záznamu ve Wikidatech</xhtml:h2>
    <xhtml:p>Z položek na vstupu (<xhtml:code>bne:collect-open-refine-items</xhtml:code>) vytvoří jednu entitu TEI
     (<xhtml:code>tei:person</xhtml:code>, <xhtml:code>tei:personGrp</xhtml:code>, <xhtml:code>tei:place</xhtml:code>,
     <xhtml:code>tei:org</xhtml:code>) pro každý lokální klíč (<xhtml:code>local-entities-to-tei.xsl</xhtml:code>).
     Na výstupu je sekvence dokumentů s jednou entitou, stejně jako entity z Wikidat, které zpracovává
     <xhtml:code>bne:make-register</xhtml:code>.</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <p:input port="source" primary="true" />
  <p:output port="result" primary="true" sequence="true" />

  <p:option name="debug-path" select="()" as="xs:string?" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>

  <p:variable name="debug" select="$debug-path || '' ne ''" />
  <p:variable name="output-debug-path" select="if($debug) then $debug-path || '/make-local-entities' else ''" />

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/wikidata/local-entities-to-tei.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$output-debug-path}" file-name="local-entities.xml" base-uri="{$base-uri}" debug="{$debug}" />

  <p:for-each>
   <p:with-input select="/*/*" />
   <p:identity />
  </p:for-each>

 </p:declare-step>


 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="bne:insert-wikidata-to-edition" name="inserting-wikidata-to-edition">

  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2>Insert Wikidata identifiers into the edition</xhtml:h2>
    <xhtml:p>Adds <xhtml:code>@key</xhtml:code> to the elements of the TEI edition on the source port (one range
     of chapters) that were annotated in OpenRefine, and reports how the rows of the exports were matched. The
     key is <xhtml:code>wikidata-Q…</xhtml:code> for rows with a <xhtml:code>WikidataID</xhtml:code> and a local
     key <xhtml:code>balbin-&lt;type&gt;-&lt;slug&gt;</xhtml:code> for the others.</xhtml:p>
    <xhtml:ol>
     <xhtml:li>The rows of the exports come on the <xhtml:code>items</xhtml:code> port, with the keys already
      assigned (<xhtml:code>bne:collect-open-refine-items</xhtml:code>); only the exports whose
      <xhtml:code>@range</xhtml:code> equals the option <xhtml:code>range</xhtml:code> are used (all when it is
      empty).</xhtml:li>
     <xhtml:li><xhtml:code>tei-insert-wikidata-keys.xsl</xhtml:code> matches every row with a key to the
      element whose <xhtml:code>@xml:id</xhtml:code> equals the <xhtml:code>ID</xhtml:code> column; duplicate IDs in the edition are resolved by the text of the element
      (Originál), the page (Edice) and the surrounding words (Kontext). Rows that cannot be matched to exactly
      one element, and elements claimed by different identifiers, get no key and are listed in the
      report.</xhtml:li>
    </xhtml:ol>
    <xhtml:p>The IDs in the exports must come from the same conversion of the TEI file as the one on the source
     port (see <xhtml:code>docs/gotchas.md</xhtml:code>).</xhtml:p>
    <xhtml:p>Ports: <xhtml:code>result</xhtml:code> – the edition with keys; <xhtml:code>report</xhtml:code> –
     <xhtml:code>bne:report</xhtml:code> with a <xhtml:code>bne:summary</xhtml:code> and the lists of matched,
     not found, ambiguous and conflicting rows.</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>Vložení identifikátorů z Wikidat do edice</xhtml:h2>
    <xhtml:p>Přidá <xhtml:code>@key</xhtml:code> prvkům edice TEI na vstupu (jeden rozsah kapitol), které byly
     anotovány v OpenRefine, a vytvoří report o spárování řádků exportů. Klíč je
     <xhtml:code>wikidata-Q…</xhtml:code> u řádků s <xhtml:code>WikidataID</xhtml:code> a lokální klíč
     <xhtml:code>balbin-&lt;typ&gt;-&lt;slug&gt;</xhtml:code> u ostatních.</xhtml:p>
    <xhtml:ol>
     <xhtml:li>Řádky exportů přicházejí na port <xhtml:code>items</xhtml:code> s už přiřazenými klíči
      (<xhtml:code>bne:collect-open-refine-items</xhtml:code>); použijí se jen exporty, jejichž
      <xhtml:code>@range</xhtml:code> odpovídá volbě <xhtml:code>range</xhtml:code> (všechny, je-li
      prázdná).</xhtml:li>
     <xhtml:li><xhtml:code>tei-insert-wikidata-keys.xsl</xhtml:code> spáruje každý řádek s klíčem s prvkem, jehož <xhtml:code>@xml:id</xhtml:code> odpovídá sloupci
      <xhtml:code>ID</xhtml:code>; duplicitní identifikátory v edici rozliší podle textu prvku (Originál), strany
      (Edice) a okolních slov (Kontext). Řádky, které nejde spárovat s právě jedním prvkem, a prvky nárokované
      různými identifikátory klíč nedostanou a jsou uvedeny v reportu.</xhtml:li>
    </xhtml:ol>
    <xhtml:p>Identifikátory v exportech musí pocházet ze stejné konverze TEI jako soubor na vstupu (viz
     <xhtml:code>docs/gotchas.md</xhtml:code>).</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input port="source" primary="true" />
  <p:input port="items" />

  <!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
  <p:output port="result" primary="true" />
  <p:output port="report" pipe="secondary@inserting-keys" />

  <!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
  <p:option name="debug-path" select="()" as="xs:string?" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>

  <p:option name="range" as="xs:string?" select="()" />
  <p:option name="replace-existing-keys" as="xs:boolean" select="true()" />

  <!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
  <p:variable name="items" select="/bne:items" pipe="items@inserting-wikidata-to-edition" />

  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
  <p:xslt name="inserting-keys">
   <p:with-input port="source" pipe="source@inserting-wikidata-to-edition" />
   <p:with-input port="stylesheet" href="../xslt/wikidata/tei-insert-wikidata-keys.xsl" />
   <p:with-option name="parameters"
    select="map {'items' : $items, 'range' : $range, 'replace-existing-keys' : $replace-existing-keys }" />
  </p:xslt>

 </p:declare-step>


 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="bne:map-entity-ids" name="mapping-entity-ids">

  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2>Map entity IDs between two versions of the edition</xhtml:h2>
    <xhtml:p>Builds a conversion table (<xhtml:code>bne:id-map</xhtml:code>) from the entity IDs of an older
     TEI file on the source port (e.g. one range of chapters) to the IDs of a newer TEI file on the
     <xhtml:code>target</xhtml:code> port (e.g. chapters 00–19). Chapters are matched by the Roman numeral in
     their heading, paragraphs are aligned by text, entities within a paragraph by text, by text in a
     neighbouring paragraph and by similar text (<xhtml:code>tei-map-entity-ids.xsl</xhtml:code>). Each entry
     carries the <xhtml:code>@key</xhtml:code> of the source element; entities without a counterpart are
     listed as <xhtml:code>bne:unmatched</xhtml:code>.</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>Mapování identifikátorů entit mezi dvěma verzemi edice</xhtml:h2>
    <xhtml:p>Vytvoří převodní tabulku (<xhtml:code>bne:id-map</xhtml:code>) z identifikátorů entit staršího
     souboru TEI na vstupu (např. jeden rozsah kapitol) na identifikátory novějšího souboru TEI na portu
     <xhtml:code>target</xhtml:code> (např. kapitoly 00–19). Kapitoly se párují podle římské číslice v nadpisu,
     odstavce se zarovnají podle textu, entity v odstavci podle textu, podle textu v sousedním odstavci a podle
     podobného textu (<xhtml:code>tei-map-entity-ids.xsl</xhtml:code>). Každá položka nese
     <xhtml:code>@key</xhtml:code> zdrojového prvku; entity bez protějšku jsou uvedeny jako
     <xhtml:code>bne:unmatched</xhtml:code>.</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <p:input port="source" primary="true" />
  <p:input port="target" />
  <p:output port="result" primary="true" />

  <p:option name="debug-path" select="()" as="xs:string?" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>

  <p:variable name="target" select="/" pipe="target@mapping-entity-ids" />

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/wikidata/tei-map-entity-ids.xsl" />
   <p:with-option name="parameters" select="map {'target' : $target }" />
  </p:xslt>

 </p:declare-step>


 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="bne:insert-keys-from-maps" name="inserting-keys-from-maps">

  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2>Insert keys into the edition from conversion tables</xhtml:h2>
    <xhtml:p>Adds to the TEI file on the source port the <xhtml:code>@key</xhtml:code>s carried by the entries
     of the conversion tables on the <xhtml:code>maps</xhtml:code> port (<xhtml:code>bne:map-entity-ids</xhtml:code>).
     Different keys for the same element are a conflict: the element gets none
     (<xhtml:code>tei-insert-keys-from-maps.xsl</xhtml:code>). The <xhtml:code>report</xhtml:code> port lists
     the conflicts, the keyed entities that could not be mapped and the entries mapped by similar text.</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>Vložení klíčů do edice podle převodních tabulek</xhtml:h2>
    <xhtml:p>Přidá do souboru TEI na vstupu klíče <xhtml:code>@key</xhtml:code> z položek převodních tabulek na
     portu <xhtml:code>maps</xhtml:code> (<xhtml:code>bne:map-entity-ids</xhtml:code>). Různé klíče pro stejný
     prvek jsou konflikt: prvek nedostane žádný (<xhtml:code>tei-insert-keys-from-maps.xsl</xhtml:code>). Port
     <xhtml:code>report</xhtml:code> uvádí konflikty, entity s klíčem, které nešlo namapovat, a položky
     namapované podle podobného textu.</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <p:input port="source" primary="true" />
  <p:input port="maps" sequence="true" />
  <p:output port="result" primary="true" />
  <p:output port="report" pipe="secondary@inserting-keys" />

  <p:option name="debug-path" select="()" as="xs:string?" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
  <p:option name="replace-existing-keys" as="xs:boolean" select="true()" />

  <p:wrap-sequence wrapper="bne:id-maps">
   <p:with-input pipe="maps@inserting-keys-from-maps" />
  </p:wrap-sequence>
  <p:variable name="maps" select="/bne:id-maps/bne:id-map" />

  <p:xslt name="inserting-keys">
   <p:with-input port="source" pipe="source@inserting-keys-from-maps" />
   <p:with-input port="stylesheet" href="../xslt/wikidata/tei-insert-keys-from-maps.xsl" />
   <p:with-option name="parameters" select="map {'maps' : $maps, 'replace-existing-keys' : $replace-existing-keys }" />
  </p:xslt>

 </p:declare-step>


</p:library>