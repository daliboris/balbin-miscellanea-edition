<p:library  xmlns:p="http://www.w3.org/ns/xproc" 
 xmlns:xs="http://www.w3.org/2001/XMLSchema" 
 xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
 xmlns:array = "http://www.w3.org/2005/xpath-functions/array" 
 xmlns:xhtml="http://www.w3.org/1999/xhtml"
 version="3.1">
 
 <p:documentation>
  <xhtml:section>
   <xhtml:h1></xhtml:h1>
   <xhtml:p></xhtml:p>
  </xhtml:section>
 </p:documentation>
 
 <!-- 
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="bne:get-wikidata" name="getting-wikidata">
  <p:documentation>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>Získat Wikidata</xhtml:h2>
    <xhtml:p>Ze seznamu zpracovaných položek (pomocí OpenRefine) získá jejich metadata na základě přiřazeného identifikátoru.</xhtml:p>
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
   <xhtml:section>
    <xhtml:h2></xhtml:h2>
    <xhtml:p></xhtml:p>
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
 
 
</p:library>