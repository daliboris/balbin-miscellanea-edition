<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:c="http://www.w3.org/ns/xproc-step"
 xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 exclude-result-prefixes="xs c xd"
 version="3.0">

 <xd:doc scope="stylesheet" xml:lang="en">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> 2026-11-29</xd:p>
   <xd:p>Reads the OpenRefine JSON exports listed in one or more <xd:i>c:directory</xd:i> documents (attribute
    <xd:i>c:file/@full-path</xd:i> holds the absolute URI) and turns every row of the array <xd:i>rows</xd:i> into
    a <xd:i>bne:item</xd:i> with the columns needed to find the annotated element in the TEI edition and to
    describe the entity.</xd:p>
   <xd:p>Input: a <xd:i>c:directory</xd:i>, or any wrapper (e.g. <xd:i>bne:directories</xd:i>) of several
    <xd:i>c:directory</xd:i> elements; <xd:i>c:directory/@range</xd:i>, when present, names the range of chapters
    the exports belong to.</xd:p>
   <xd:p>Output: <xd:i>bne:items</xd:i> with one <xd:i>bne:export</xd:i> per file (<xd:i>@range</xd:i> copied from
    the directory); each item carries <xd:i>@row</xd:i> (position in the file), <xd:i>@id</xd:i> (column ID),
    <xd:i>@type</xd:i> (person, noble-house, place, organization; from the prefix of the ID, else from the column
    Typ), <xd:i>@wikidata</xd:i> (WikidataID, empty when missing), <xd:i>@key</xd:i> (<xd:i>wikidata-Q…</xd:i>,
    empty when there is no WikidataID; local keys are assigned by <xd:i>open-refine-assign-local-keys.xsl</xd:i>),
    <xd:i>@label</xd:i> (column Wikidata, the normalized name), <xd:i>@original</xd:i> (form in the text),
    <xd:i>@context</xd:i> (column Kontext) and <xd:i>@page</xd:i> (<xd:i>@xml:id</xd:i> of the page taken from the
    URL in the column Edice), and one <xd:i>bne:field</xd:i> for every non-empty supplementary column
    (<xd:i>$data-columns</xd:i>).</xd:p>
  </xd:desc>
 </xd:doc>
 <xd:doc scope="stylesheet" xml:lang="cs">
  <xd:desc>
   <xd:p><xd:b>Vytvořeno:</xd:b> 2026-11-29</xd:p>
   <xd:p>Načte exporty JSON z OpenRefine uvedené v jednom nebo více dokumentech <xd:i>c:directory</xd:i> (atribut
    <xd:i>c:file/@full-path</xd:i> obsahuje absolutní URI) a z každého řádku pole <xd:i>rows</xd:i> vytvoří
    <xd:i>bne:item</xd:i> se sloupci potřebnými k nalezení anotovaného prvku v edici TEI a k popisu entity.</xd:p>
   <xd:p>Vstup: <xd:i>c:directory</xd:i> nebo libovolný obal (např. <xd:i>bne:directories</xd:i>) několika prvků
    <xd:i>c:directory</xd:i>; <xd:i>c:directory/@range</xd:i>, pokud existuje, určuje rozsah kapitol, k němuž
    exporty patří.</xd:p>
   <xd:p>Výstup: <xd:i>bne:items</xd:i> s jedním <xd:i>bne:export</xd:i> pro každý soubor (<xd:i>@range</xd:i>
    převzatý ze složky); každá položka má <xd:i>@row</xd:i> (pořadí v souboru), <xd:i>@id</xd:i> (sloupec ID),
    <xd:i>@type</xd:i> (person, noble-house, place, organization; podle předpony ID, jinak podle sloupce Typ),
    <xd:i>@wikidata</xd:i> (WikidataID, prázdný, pokud chybí), <xd:i>@key</xd:i> (<xd:i>wikidata-Q…</xd:i>,
    prázdný, pokud WikidataID chybí; lokální klíče přiřazuje <xd:i>open-refine-assign-local-keys.xsl</xd:i>),
    <xd:i>@label</xd:i> (sloupec Wikidata, normalizované jméno), <xd:i>@original</xd:i> (podoba v textu),
    <xd:i>@context</xd:i> (sloupec Kontext) a <xd:i>@page</xd:i> (<xd:i>@xml:id</xd:i> strany z URL ve sloupci
    Edice) a jeden prvek <xd:i>bne:field</xd:i> pro každý neprázdný doplňující sloupec
    (<xd:i>$data-columns</xd:i>).</xd:p>
  </xd:desc>
 </xd:doc>

 <xsl:output indent="yes" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Supplementary columns copied to <xd:i>bne:field</xd:i>; rows without a WikidataID that agree in
   the label and in all these columns describe the same entity.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Doplňující sloupce kopírované do <xd:i>bne:field</xd:i>; řádky bez WikidataID, které se shodují
   ve jméně a ve všech těchto sloupcích, popisují stejnou entitu.</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="data-columns" as="xs:string*"
  select="('VIAF', 'NK ČR AUT', 'CAM', 'Další autority', 'Literatura', 'Poznámka', 'Popis', 'Rejstřík', 'Anotace',
  'Identifikátor')" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Builds the list of items from all listed files.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Vytvoří seznam položek ze všech vypsaných souborů.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="/">
  <bne:items>
   <xsl:if test="c:directory">
    <xsl:attribute name="directory" select="c:directory/@xml:base" />
   </xsl:if>
   <xsl:for-each select="//c:directory">
    <xsl:apply-templates select="c:file">
     <xsl:sort select="@name" />
    </xsl:apply-templates>
   </xsl:for-each>
  </bne:items>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Returns the value of a column of a row as a normalized string; JSON numbers are written without
   an exponent (e.g. VIAF identifiers).</xd:p></xd:desc>
  <xd:param name="row">The row.</xd:param>
  <xd:param name="column">The name of the column.</xd:param>
  <xd:return>The value, or an empty string.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Vrátí hodnotu sloupce řádku jako normalizovaný řetězec; čísla z JSON zapíše bez exponentu
   (např. identifikátory VIAF).</xd:p></xd:desc>
  <xd:param name="row">Řádek.</xd:param>
  <xd:param name="column">Název sloupce.</xd:param>
  <xd:return>Hodnota, nebo prázdný řetězec.</xd:return>
 </xd:doc>
 <xsl:function name="bne:value" as="xs:string">
  <xsl:param name="row" as="map(*)" />
  <xsl:param name="column" as="xs:string" />
  <xsl:variable name="value" select="$row($column)" />
  <xsl:sequence select="normalize-space(translate(string-join(
   for $v in $value return if ($v instance of xs:double) then string(xs:decimal($v)) else string($v), ' '),
   '&#xA0;', ' '))" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Determines the entity type of a row from the prefix of its ID, else from the column Typ.</xd:p></xd:desc>
  <xd:param name="id">The ID.</xd:param>
  <xd:param name="typ">The column Typ.</xd:param>
  <xd:return>person, noble-house, place, organization, or entity when unknown.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Určí typ entity řádku podle předpony jeho ID, jinak podle sloupce Typ.</xd:p></xd:desc>
  <xd:param name="id">ID.</xd:param>
  <xd:param name="typ">Sloupec Typ.</xd:param>
  <xd:return>person, noble-house, place, organization, nebo entity, pokud typ nelze určit.</xd:return>
 </xd:doc>
 <xsl:function name="bne:entity-type" as="xs:string">
  <xsl:param name="id" as="xs:string" />
  <xsl:param name="typ" as="xs:string" />
  <xsl:variable name="prefix" select="substring-before($id, '.')" />
  <xsl:sequence select="if ($prefix = 'per') then 'person'
   else if ($prefix = 'noble') then 'noble-house'
   else if ($prefix = 'plc') then 'place'
   else if ($prefix = 'org') then 'organization'
   else if ($typ = ('person', 'noble-house', 'place', 'organization')) then $typ
   else 'entity'" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>One export file: one <xd:i>bne:item</xd:i> per row.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Jeden exportovaný soubor: jedna položka <xd:i>bne:item</xd:i> pro každý řádek.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="c:file">
  <xsl:variable name="rows" select="json-doc(@full-path)?rows?*" as="map(*)*" />
  <bne:export file="{@name}" rows="{count($rows)}">
   <xsl:copy-of select="../@range" />
   <xsl:for-each select="$rows">
    <xsl:variable name="row" select="." />
    <xsl:variable name="id" select="bne:value(., 'ID')" />
    <xsl:variable name="wikidata" select="bne:value(., 'WikidataID')" />
    <xsl:variable name="url" select="string(.?Edice)" />
    <bne:item row="{position()}" id="{$id}" type="{bne:entity-type($id, bne:value(., 'Typ'))}"
     wikidata="{$wikidata}" key="{if ($wikidata) then 'wikidata-' || $wikidata else ''}"
     label="{bne:value(., 'Wikidata')}"
     original="{string(.?Originál)}" context="{string(.?Kontext)}"
     page="{if (matches($url, '[?&amp;]id=[^&amp;#]+')) then replace($url, '^.*[?&amp;]id=([^&amp;#]+).*$', '$1') else ''}">
     <xsl:for-each select="$data-columns">
      <xsl:variable name="value" select="bne:value($row, .)" />
      <xsl:if test="$value">
       <bne:field name="{.}">
        <xsl:value-of select="$value" />
       </bne:field>
      </xsl:if>
     </xsl:for-each>
    </bne:item>
   </xsl:for-each>
  </bne:export>
 </xsl:template>

</xsl:stylesheet>
