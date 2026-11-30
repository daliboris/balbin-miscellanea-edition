<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs xd tei bne"
 version="3.0">

 <xd:doc scope="stylesheet" xml:lang="en">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> 2026-11-29</xd:p>
   <xd:p>Transfers <xd:i>@key</xd:i> attributes from older TEI files into a newer one (the source document,
    e.g. chapters 00–19) using conversion tables of entity IDs (<xd:i>bne:id-map</xd:i>, see
    <xd:i>tei-map-entity-ids.xsl</xd:i>). An element gets a key when the entries pointing to it
    (<xd:i>@new</xd:i>, <xd:i>@new-n</xd:i>) carry exactly one distinct key; different keys from several
    entries are a conflict and the element gets none. A report is written as a secondary result
    document.</xd:p>
  </xd:desc>
 </xd:doc>
 <xd:doc scope="stylesheet" xml:lang="cs">
  <xd:desc>
   <xd:p><xd:b>Vytvořeno:</xd:b> 2026-11-29</xd:p>
   <xd:p>Přenese atributy <xd:i>@key</xd:i> ze starších souborů TEI do novějšího (vstupní dokument, např.
    kapitoly 00–19) podle převodních tabulek identifikátorů entit (<xd:i>bne:id-map</xd:i>, viz
    <xd:i>tei-map-entity-ids.xsl</xd:i>). Prvek dostane klíč, pokud položky, které na něj ukazují
    (<xd:i>@new</xd:i>, <xd:i>@new-n</xd:i>), nesou právě jeden klíč; různé klíče z několika položek jsou
    konflikt a prvek nedostane žádný. Report se zapíše jako vedlejší výsledný dokument.</xd:p>
  </xd:desc>
 </xd:doc>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The conversion tables.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Převodní tabulky.</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="maps" as="element(bne:id-map)*" required="yes" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>When true, existing <xd:i>@key</xd:i> attributes starting with <xd:i>wikidata-</xd:i> or
   <xd:i>$local-key-prefix</xd:i> are removed first.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Pokud je true, nejprve se odstraní stávající atributy <xd:i>@key</xd:i> začínající
   <xd:i>wikidata-</xd:i> nebo <xd:i>$local-key-prefix</xd:i>.</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="replace-existing-keys" as="xs:boolean" select="true()" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Prefix of the local keys (entities without a Wikidata record).</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Předpona lokálních klíčů (entit bez záznamu ve Wikidatech).</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="local-key-prefix" as="xs:string" select="'balbin-'" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>URI of the report (secondary result document).</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>URI reportu (vedlejšího výsledného dokumentu).</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="report-uri" as="xs:string" select="'report.xml'" />

 <xsl:mode on-no-match="shallow-copy" />

 <xsl:key name="id" match="*[@xml:id]" use="@xml:id" />
 <xsl:key name="entry" match="bne:entry" use="@new || '#' || @new-n" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Entries with a key from all tables, each marked with the table's source.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Položky s klíčem ze všech tabulek, každá označená zdrojem tabulky.</xd:p></xd:desc>
 </xd:doc>
 <xsl:variable name="entries" as="document-node()">
  <xsl:document>
   <bne:entries>
    <xsl:for-each select="$maps">
     <xsl:variable name="source" select="@source" />
     <xsl:for-each select="bne:entries/bne:entry[@key]">
      <xsl:copy>
       <xsl:attribute name="map" select="$source" />
       <xsl:copy-of select="@*" />
      </xsl:copy>
     </xsl:for-each>
    </xsl:for-each>
   </bne:entries>
  </xsl:document>
 </xsl:variable>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Groups of entries pointing to the same target element whose keys differ.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Skupiny položek ukazujících na stejný cílový prvek, jejichž klíče se liší.</xd:p></xd:desc>
 </xd:doc>
 <xsl:variable name="conflicts" as="element(bne:conflict)*">
  <xsl:for-each-group select="$entries//bne:entry" group-by="@new || '#' || @new-n">
   <xsl:if test="count(distinct-values(current-group()/@key)) gt 1">
    <bne:conflict new="{@new}" new-n="{@new-n}">
     <xsl:sequence select="current-group()" />
    </bne:conflict>
   </xsl:if>
  </xsl:for-each-group>
 </xsl:variable>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Copies the document and writes the report.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Zkopíruje dokument a zapíše report.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="/">
  <xsl:apply-templates />
  <xsl:result-document href="{$report-uri}" indent="yes">
   <xsl:call-template name="report" />
  </xsl:result-document>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Element with <xd:i>@xml:id</xd:i>: adds the transferred key.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Prvek s <xd:i>@xml:id</xd:i>: přidá přenesený klíč.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="*[@xml:id]">
  <xsl:variable name="n" select="count(key('id', @xml:id)[. &lt;&lt; current()]) + 1" />
  <xsl:variable name="keys" select="distinct-values(key('entry', @xml:id || '#' || $n, $entries)/@key)" />
  <xsl:copy>
   <xsl:copy-of select="if ($replace-existing-keys)
    then @* except @key[starts-with(., 'wikidata-') or starts-with(., $local-key-prefix)] else @*" />
   <xsl:if test="count($keys) eq 1">
    <xsl:attribute name="key" select="$keys" />
   </xsl:if>
   <xsl:apply-templates />
  </xsl:copy>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The report: summary, one line per table, conflicts and keyed entities that could not be
   mapped (to be annotated or checked by hand).</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Report: souhrn, jeden řádek pro každou tabulku, konflikty a entity s klíčem, které nešlo
   namapovat (k ruční anotaci nebo kontrole).</xd:p></xd:desc>
 </xd:doc>
 <xsl:template name="report">
  <xsl:variable name="conflicting" select="$conflicts/bne:entry" />
  <xsl:variable name="keyed-elements" select="distinct-values($entries//bne:entry[not(@new || '#' || @new-n = $conflicts/(@new || '#' || @new-n))]/(@new || '#' || @new-n))" />
  <bne:report target="{base-uri(/*)}">
   <bne:summary
    maps="{count($maps)}"
    keyed-in-sources="{sum($maps/bne:summary/@keyed)}"
    keyed-mapped="{count($entries//bne:entry)}"
    keyed-unmatched="{sum($maps/bne:summary/@keyed-unmatched)}"
    elements-keyed="{count($keyed-elements)}"
    conflicts="{count($conflicts)}" />
   <bne:maps>
    <xsl:for-each select="$maps">
     <bne:map source="{@source}">
      <xsl:copy-of select="bne:summary/@*" />
     </bne:map>
    </xsl:for-each>
   </bne:maps>
   <bne:conflicts>
    <xsl:sequence select="$conflicts" />
   </bne:conflicts>
   <bne:keyed-unmatched>
    <xsl:for-each select="$maps">
     <xsl:variable name="source" select="@source" />
     <xsl:for-each select="bne:unmatched-entities/bne:unmatched[@key]">
      <xsl:copy>
       <xsl:attribute name="map" select="$source" />
       <xsl:copy-of select="@*" />
      </xsl:copy>
     </xsl:for-each>
    </xsl:for-each>
   </bne:keyed-unmatched>
   <bne:fuzzy>
    <xsl:sequence select="$entries//bne:entry[@method = ('fuzzy', 'fuzzy-neighbour')]" />
   </bne:fuzzy>
  </bne:report>
 </xsl:template>

</xsl:stylesheet>
