<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs xd tei"
 version="3.0">

 <xd:doc scope="stylesheet" xml:lang="en">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> 2026-11-29</xd:p>
   <xd:p>Converts the entities of OpenRefine exports that have no Wikidata record (items with
    <xd:i>@local="true"</xd:i>, see <xd:i>open-refine-assign-local-keys.xsl</xd:i>) to TEI entities for the
    registers, in the same shape as <xd:i>wikidata-xml-to-tei.xsl</xd:i> makes them from Wikidata.</xd:p>
   <xd:p>One entity per local key, made from the first item of the key: <xd:i>tei:person</xd:i>,
    <xd:i>tei:personGrp</xd:i> (noble house), <xd:i>tei:place</xd:i> or <xd:i>tei:org</xd:i> with
    <xd:i>@xml:id</xd:i> = the key; the name (<xd:i>type="main"</xd:i>) from the column Wikidata, the sort name
    (<xd:i>type="sort"</xd:i>) from the column Rejstřík or the name; notes from the columns Popis, Poznámka,
    Anotace, Literatura and Další autority (the last one only when it holds more than links); links
    (<xd:i>tei:ptr</xd:i>) from VIAF, NK ČR AUT, CAM and the URLs in Další autority. Noble houses have the links
    inside a <xd:i>tei:note</xd:i>, as <xd:i>tei-fix-element-order.xsl</xd:i> does.</xd:p>
   <xd:p>Output: <xd:i>bne:entities</xd:i> with the TEI entities as children.</xd:p>
  </xd:desc>
 </xd:doc>
 <xd:doc scope="stylesheet" xml:lang="cs">
  <xd:desc>
   <xd:p><xd:b>Vytvořeno:</xd:b> 2026-11-29</xd:p>
   <xd:p>Převede entity z exportů OpenRefine, které nemají záznam ve Wikidatech (položky s
    <xd:i>@local="true"</xd:i>, viz <xd:i>open-refine-assign-local-keys.xsl</xd:i>), na entity TEI pro rejstříky
    ve stejné podobě, v jaké je z Wikidat vytváří <xd:i>wikidata-xml-to-tei.xsl</xd:i>.</xd:p>
   <xd:p>Jedna entita pro každý lokální klíč, vytvořená z první položky s tímto klíčem: <xd:i>tei:person</xd:i>,
    <xd:i>tei:personGrp</xd:i> (rod), <xd:i>tei:place</xd:i> nebo <xd:i>tei:org</xd:i> s <xd:i>@xml:id</xd:i> =
    klíč; jméno (<xd:i>type="main"</xd:i>) ze sloupce Wikidata, jméno pro řazení (<xd:i>type="sort"</xd:i>) ze
    sloupce Rejstřík nebo ze jména; poznámky ze sloupců Popis, Poznámka, Anotace, Literatura a Další autority
    (ten jen tehdy, obsahuje-li víc než odkazy); odkazy (<xd:i>tei:ptr</xd:i>) z VIAF, NK ČR AUT, CAM a z adres
    URL ve sloupci Další autority. Rody mají odkazy uvnitř <xd:i>tei:note</xd:i>, stejně jako po
    <xd:i>tei-fix-element-order.xsl</xd:i>.</xd:p>
   <xd:p>Výstup: <xd:i>bne:entities</xd:i> s entitami TEI jako potomky.</xd:p>
  </xd:desc>
 </xd:doc>

 <xsl:output indent="yes" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Regular expression of a URL inside a free text.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Regulární výraz adresy URL ve volném textu.</xd:p></xd:desc>
 </xd:doc>
 <xsl:variable name="url-pattern" as="xs:string" select="'https?://[^\s;]+[^\s;.,]'" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>One entity per local key.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Jedna entita pro každý lokální klíč.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="/">
  <bne:entities>
   <xsl:for-each-group select="//bne:item[@local = 'true'][@key ne '']" group-by="@key">
    <xsl:apply-templates select="current-group()[1]" />
   </xsl:for-each-group>
  </bne:entities>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Value of a supplementary column of an item.</xd:p></xd:desc>
  <xd:param name="item">The item.</xd:param>
  <xd:param name="name">The name of the column.</xd:param>
  <xd:return>The value, or an empty string.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Hodnota doplňujícího sloupce položky.</xd:p></xd:desc>
  <xd:param name="item">Položka.</xd:param>
  <xd:param name="name">Název sloupce.</xd:param>
  <xd:return>Hodnota, nebo prázdný řetězec.</xd:return>
 </xd:doc>
 <xsl:function name="bne:field" as="xs:string">
  <xsl:param name="item" as="element(bne:item)" />
  <xsl:param name="name" as="xs:string" />
  <xsl:sequence select="string($item/bne:field[@name = $name])" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The URLs in a free text.</xd:p></xd:desc>
  <xd:param name="text">The text.</xd:param>
  <xd:return>The URLs.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Adresy URL ve volném textu.</xd:p></xd:desc>
  <xd:param name="text">Text.</xd:param>
  <xd:return>Adresy URL.</xd:return>
 </xd:doc>
 <xsl:function name="bne:urls" as="xs:string*">
  <xsl:param name="text" as="xs:string" />
  <xsl:sequence select="analyze-string($text, $url-pattern)/*:match/string()" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The type of a link by its host, with the values used by <xd:i>wikidata-xml-to-tei.xsl</xd:i>.</xd:p></xd:desc>
  <xd:param name="url">The URL.</xd:param>
  <xd:return>Wikipedie, Wikidata, VIAF, NKČR-AUT or other.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Typ odkazu podle serveru, s hodnotami používanými v <xd:i>wikidata-xml-to-tei.xsl</xd:i>.</xd:p></xd:desc>
  <xd:param name="url">Adresa URL.</xd:param>
  <xd:return>Wikipedie, Wikidata, VIAF, NKČR-AUT nebo other.</xd:return>
 </xd:doc>
 <xsl:function name="bne:link-type" as="xs:string">
  <xsl:param name="url" as="xs:string" />
  <xsl:sequence select="if (matches($url, '^https?://[^/]*wikipedia\.org/')) then 'Wikipedie'
   else if (matches($url, '^https?://[^/]*wikidata\.org/')) then 'Wikidata'
   else if (matches($url, '^https?://[^/]*viaf\.org/')) then 'VIAF'
   else if (matches($url, '^https?://aleph\.nkp\.cz/')) then 'NKČR-AUT'
   else 'other'" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>One entity, made from the first item of its key.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Jedna entita vytvořená z první položky svého klíče.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="bne:item">
  <xsl:variable name="item" select="." />
  <xsl:variable name="element" select="if (@type = 'noble-house') then 'personGrp'
   else if (@type = 'place') then 'place' else if (@type = 'organization') then 'org' else 'person'" />
  <xsl:variable name="name-element" select="if (@type = 'place') then 'placeName'
   else if (@type = 'organization') then 'orgName' else 'persName'" />
  <xsl:variable name="label" select="(normalize-space(@label)[.], normalize-space(@original))[1]" />
  <xsl:variable name="authorities" select="bne:field(., 'Další autority')" />
  <xsl:variable name="cam" select="bne:field(., 'CAM')" />

  <xsl:variable name="notes" as="element(tei:note)*">
   <xsl:if test="bne:field(., 'Popis')">
    <note type="{if ($element = 'person') then 'bio' else 'description'}">
     <xsl:value-of select="bne:field(., 'Popis')" />
    </note>
   </xsl:if>
   <xsl:if test="bne:field(., 'Poznámka')">
    <note type="remark"><xsl:value-of select="bne:field(., 'Poznámka')" /></note>
   </xsl:if>
   <xsl:if test="bne:field(., 'Anotace')">
    <note type="annotation"><xsl:value-of select="bne:field(., 'Anotace')" /></note>
   </xsl:if>
   <xsl:if test="bne:field(., 'Literatura')">
    <note type="literature"><xsl:value-of select="bne:field(., 'Literatura')" /></note>
   </xsl:if>
   <!-- links alone become pointers; text around them is kept in a note -->
   <xsl:if test="matches(replace($authorities, $url-pattern, ''), '\w')">
    <note type="authorities"><xsl:value-of select="$authorities" /></note>
   </xsl:if>
  </xsl:variable>

  <xsl:variable name="pointers" as="element(tei:ptr)*">
   <xsl:variable name="viaf" select="bne:field(., 'VIAF')" />
   <xsl:if test="$viaf">
    <ptr type="VIAF" target="{if (matches($viaf, '^https?://')) then iri-to-uri($viaf) else 'https://viaf.org/viaf/' || encode-for-uri($viaf)}" />
   </xsl:if>
   <xsl:variable name="nk" select="bne:field(., 'NK ČR AUT')" />
   <xsl:if test="$nk">
    <ptr type="NKČR-AUT" target="{if (matches($nk, '^https?://')) then iri-to-uri($nk)
     else 'https://aleph.nkp.cz/F/?func=find-c&amp;local_base=aut&amp;ccl_term=ica=' || encode-for-uri($nk)}" />
   </xsl:if>
   <xsl:if test="matches($cam, '^https?://')">
    <ptr type="CAM" target="{iri-to-uri($cam)}" />
   </xsl:if>
   <xsl:for-each select="distinct-values(bne:urls($authorities))">
    <ptr type="{bne:link-type(.)}" target="{iri-to-uri(.)}" />
   </xsl:for-each>
  </xsl:variable>

  <xsl:element name="{$element}">
   <xsl:attribute name="xml:id" select="@key" />
   <xsl:attribute name="xml:lang" select="'cs'" />
   <xsl:element name="{$name-element}">
    <xsl:attribute name="type" select="'main'" />
    <xsl:value-of select="$label" />
   </xsl:element>
   <xsl:element name="{$name-element}">
    <xsl:attribute name="type" select="'sort'" />
    <xsl:value-of select="(bne:field(., 'Rejstřík')[.], $label)[1]" />
   </xsl:element>
   <xsl:if test="$cam and not(matches($cam, '^https?://'))">
    <note type="CAM"><xsl:value-of select="$cam" /></note>
   </xsl:if>
   <xsl:sequence select="$notes" />
   <xsl:choose>
    <!-- tei:personGrp does not allow tei:ptr -->
    <xsl:when test="$element = 'personGrp' and exists($pointers)">
     <note><xsl:sequence select="$pointers" /></note>
    </xsl:when>
    <xsl:otherwise>
     <xsl:sequence select="$pointers" />
    </xsl:otherwise>
   </xsl:choose>
  </xsl:element>
 </xsl:template>

</xsl:stylesheet>
