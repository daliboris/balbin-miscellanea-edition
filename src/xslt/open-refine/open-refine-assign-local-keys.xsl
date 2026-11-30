<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:map="http://www.w3.org/2005/xpath-functions/map"
 xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 exclude-result-prefixes="xs map xd"
 version="3.0">

 <xd:doc scope="stylesheet" xml:lang="en">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> 2026-11-29</xd:p>
   <xd:p>Assigns a local key (<xd:i>balbin-&lt;type&gt;-&lt;slug&gt;</xd:i>) to the items of OpenRefine exports
    without a WikidataID (output of <xd:i>open-refine-json-to-items.xsl</xd:i>), so that these entities also get
    a record in the TEI registers and a reference in the edition.</xd:p>
   <xd:p>Items describing the same entity share one key:</xd:p>
   <xd:ul>
    <xd:li>items with the same type and the same column Identifikátor (a local identifier assigned in
     OpenRefine);</xd:li>
    <xd:li>otherwise items with the same type and label (column Wikidata) whose supplementary columns
     (<xd:i>bne:field</xd:i>) are identical and not all empty;</xd:li>
    <xd:li>otherwise every row is a separate entity; a row repeated with the same range, ID and label counts
     once.</xd:li>
   </xd:ul>
   <xd:p>The slug is made from Identifikátor (used as is when it already starts with <xd:i>$prefix</xd:i>), else
    from the label, else from the form in the text: lower case, without diacritics, other characters replaced
    by hyphens, at most <xd:i>$max-slug-length</xd:i> characters. Different entities of the same type with the
    same slug are numbered in the order of their first row (the first one without a number, then
    <xd:i>-2</xd:i>, <xd:i>-3</xd:i> …), so the keys must be assigned over all exports at once.</xd:p>
   <xd:p>Output: the input with <xd:i>@key</xd:i> and <xd:i>@local="true"</xd:i> on the items that got a local
    key.</xd:p>
  </xd:desc>
 </xd:doc>
 <xd:doc scope="stylesheet" xml:lang="cs">
  <xd:desc>
   <xd:p><xd:b>Vytvořeno:</xd:b> 2026-11-29</xd:p>
   <xd:p>Přiřadí lokální klíč (<xd:i>balbin-&lt;typ&gt;-&lt;slug&gt;</xd:i>) položkám exportů z OpenRefine bez
    WikidataID (výstup <xd:i>open-refine-json-to-items.xsl</xd:i>), aby i tyto entity dostaly záznam v rejstřících
    TEI a odkaz v edici.</xd:p>
   <xd:p>Položky popisující stejnou entitu sdílejí jeden klíč:</xd:p>
   <xd:ul>
    <xd:li>položky se stejným typem a stejným sloupcem Identifikátor (lokální identifikátor přidělený
     v OpenRefine);</xd:li>
    <xd:li>jinak položky se stejným typem a jménem (sloupec Wikidata), jejichž doplňující sloupce
     (<xd:i>bne:field</xd:i>) jsou totožné a nejsou všechny prázdné;</xd:li>
    <xd:li>jinak je každý řádek samostatná entita; řádek opakovaný se stejným rozsahem, ID a jménem se počítá
     jednou.</xd:li>
   </xd:ul>
   <xd:p>Slug vznikne ze sloupce Identifikátor (ten se použije beze změny, pokud už začíná
    <xd:i>$prefix</xd:i>), jinak ze jména, jinak z podoby v textu: malá písmena, bez diakritiky, ostatní znaky
    nahrazené pomlčkami, nejvýše <xd:i>$max-slug-length</xd:i> znaků. Různé entity téhož typu se stejným slugem
    se číslují v pořadí svého prvního řádku (první bez čísla, pak <xd:i>-2</xd:i>, <xd:i>-3</xd:i> …), proto se
    klíče musí přidělit najednou pro všechny exporty.</xd:p>
   <xd:p>Výstup: vstup s <xd:i>@key</xd:i> a <xd:i>@local="true"</xd:i> u položek, které dostaly lokální
    klíč.</xd:p>
  </xd:desc>
 </xd:doc>

 <xsl:output indent="yes" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Prefix of the local keys.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Předpona lokálních klíčů.</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="prefix" as="xs:string" select="'balbin-'" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Maximum length of the slug (before a number is appended).</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Největší délka slugu (před připojením čísla).</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="max-slug-length" as="xs:integer" select="60" />

 <xsl:mode on-no-match="shallow-copy" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Items that need a local key: with an ID, without a WikidataID.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Položky, které potřebují lokální klíč: s ID, bez WikidataID.</xd:p></xd:desc>
 </xd:doc>
 <xsl:variable name="local-items" select="//bne:item[@id ne ''][@wikidata eq '']" as="element(bne:item)*" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Normalizes a text (whitespace, non-breaking spaces).</xd:p></xd:desc>
  <xd:param name="text">The text.</xd:param>
  <xd:return>The normalized text.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Normalizuje text (bílé znaky, nezlomitelné mezery).</xd:p></xd:desc>
  <xd:param name="text">Text.</xd:param>
  <xd:return>Normalizovaný text.</xd:return>
 </xd:doc>
 <xsl:function name="bne:norm" as="xs:string">
  <xsl:param name="text" as="xs:string?" />
  <xsl:sequence select="normalize-space(translate($text, '&#xA0;&#x202F;', '  '))" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The local identifier from the column Identifikátor.</xd:p></xd:desc>
  <xd:param name="item">The item.</xd:param>
  <xd:return>The identifier, or an empty string.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Lokální identifikátor ze sloupce Identifikátor.</xd:p></xd:desc>
  <xd:param name="item">Položka.</xd:param>
  <xd:return>Identifikátor, nebo prázdný řetězec.</xd:return>
 </xd:doc>
 <xsl:function name="bne:identifier" as="xs:string">
  <xsl:param name="item" as="element(bne:item)" />
  <xsl:sequence select="bne:norm($item/bne:field[@name = 'Identifikátor'])" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The key of the group of items describing the same entity (see the stylesheet description).</xd:p></xd:desc>
  <xd:param name="item">The item.</xd:param>
  <xd:return>The group key.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Klíč skupiny položek popisujících stejnou entitu (viz popis šablony).</xd:p></xd:desc>
  <xd:param name="item">Položka.</xd:param>
  <xd:return>Klíč skupiny.</xd:return>
 </xd:doc>
 <xsl:function name="bne:group-key" as="xs:string">
  <xsl:param name="item" as="element(bne:item)" />
  <xsl:variable name="identifier" select="bne:identifier($item)" />
  <xsl:sequence select="string-join(
   if ($identifier) then ('identifier', $item/@type, $identifier)
   else if ($item/bne:field) then ('data', $item/@type, bne:norm($item/@label),
    for $field in $item/bne:field return $field/@name || '=' || bne:norm($field))
   else ('row', $item/@type, $item/../@range, $item/@id, bne:norm($item/@label)),
   '&#xA;')" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Makes a slug from a text: lower case, without diacritics, runs of other characters replaced by
   one hyphen, shortened to <xd:i>$max-slug-length</xd:i> characters.</xd:p></xd:desc>
  <xd:param name="text">The text.</xd:param>
  <xd:return>The slug; <xd:i>entity</xd:i> when nothing remains.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Vytvoří z textu slug: malá písmena, bez diakritiky, úseky ostatních znaků nahrazené jednou
   pomlčkou, zkrácený na <xd:i>$max-slug-length</xd:i> znaků.</xd:p></xd:desc>
  <xd:param name="text">Text.</xd:param>
  <xd:return>Slug; <xd:i>entity</xd:i>, pokud nic nezbude.</xd:return>
 </xd:doc>
 <xsl:function name="bne:slug" as="xs:string">
  <xsl:param name="text" as="xs:string?" />
  <xsl:variable name="ascii" select="lower-case($text)
   => replace('ß', 'ss') => replace('æ', 'ae') => replace('œ', 'oe')
   => translate('łøđ', 'lod')
   => normalize-unicode('NFD') => replace('\p{Mn}', '')" />
  <xsl:variable name="slug" select="replace($ascii, '[^a-z0-9]+', '-') => replace('^-+|-+$', '')" />
  <xsl:variable name="slug" select="substring($slug, 1, $max-slug-length) => replace('-+$', '')" />
  <xsl:sequence select="if ($slug) then $slug else 'entity'" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Map from the group key to the local key.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Mapa z klíče skupiny na lokální klíč.</xd:p></xd:desc>
 </xd:doc>
 <xsl:variable name="keys" as="map(xs:string, xs:string)">
  <xsl:variable name="groups" as="element(bne:group)*">
   <!-- groups come in the order of their first item -->
   <xsl:for-each-group select="$local-items" group-by="bne:group-key(.)">
    <xsl:variable name="identifier" select="bne:identifier(.)" />
    <bne:group key="{current-grouping-key()}" type="{@type}">
     <xsl:choose>
      <xsl:when test="starts-with($identifier, $prefix)">
       <xsl:attribute name="fixed" select="$identifier" />
      </xsl:when>
      <xsl:otherwise>
       <xsl:attribute name="slug" select="bne:slug(($identifier[.], bne:norm(@label)[.], bne:norm(@original))[1])" />
      </xsl:otherwise>
     </xsl:choose>
    </bne:group>
   </xsl:for-each-group>
  </xsl:variable>
  <xsl:map>
   <xsl:for-each select="$groups[@fixed]">
    <xsl:map-entry key="string(@key)" select="string(@fixed)" />
   </xsl:for-each>
   <xsl:for-each-group select="$groups[@slug]" group-by="@type || '-' || @slug">
    <xsl:for-each select="current-group()">
     <xsl:map-entry key="string(@key)"
      select="$prefix || current-grouping-key() || (if (position() gt 1) then '-' || position() else '')" />
    </xsl:for-each>
   </xsl:for-each-group>
  </xsl:map>
 </xsl:variable>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Item without a WikidataID: adds the local key.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Položka bez WikidataID: přidá lokální klíč.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="bne:item[@id ne ''][@wikidata eq '']">
  <xsl:copy>
   <xsl:copy-of select="@* except @key" />
   <xsl:attribute name="key" select="$keys(bne:group-key(.))" />
   <xsl:attribute name="local" select="true()" />
   <xsl:copy-of select="node()" />
  </xsl:copy>
 </xsl:template>

</xsl:stylesheet>
