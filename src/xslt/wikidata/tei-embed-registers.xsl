<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs xd tei bne"
 expand-text="yes"
 version="3.0">

 <xd:doc scope="stylesheet" xml:lang="en">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> 2026-11-29</xd:p>
   <xd:p>Embeds the entity registers (built by <xd:i>bne:convert-wikidata-to-tei</xd:i> from the OpenRefine
    exports and Wikidata) into the TEI document with the text: the lists (<xd:i>tei:listPerson</xd:i>,
    <xd:i>tei:listPlace</xd:i>, <xd:i>tei:listOrg</xd:i>, …) from the <xd:i>tei:standOff</xd:i> of every
    register are copied, in the order of the registers, to the end of the <xd:i>tei:standOff</xd:i> of the
    text. When the text has no <xd:i>tei:standOff</xd:i>, one is created before <xd:i>tei:text</xd:i> (TEI
    allows <xd:i>tei:standOff</xd:i> and <xd:i>tei:facsimile</xd:i> in any order between
    <xd:i>tei:teiHeader</xd:i> and <xd:i>tei:text</xd:i>).</xd:p>
   <xd:p>The copied elements are rebuilt in the TEI namespace without a prefix and without the namespace
    declarations of the register files. Duplicate <xd:i>@xml:id</xd:i> values (within the registers or between
    the registers and the text) are reported by <xd:i>xsl:message</xd:i>, not resolved.</xd:p>
  </xd:desc>
 </xd:doc>
 <xd:doc scope="stylesheet" xml:lang="cs">
  <xd:desc>
   <xd:p><xd:b>Vytvořeno:</xd:b> 2026-11-29</xd:p>
   <xd:p>Vloží rejstříky entit (vytvořené krokem <xd:i>bne:convert-wikidata-to-tei</xd:i> z exportů OpenRefine
    a z Wikidat) do dokumentu TEI s textem: seznamy (<xd:i>tei:listPerson</xd:i>, <xd:i>tei:listPlace</xd:i>,
    <xd:i>tei:listOrg</xd:i>, …) z <xd:i>tei:standOff</xd:i> každého rejstříku zkopíruje v pořadí rejstříků na
    konec <xd:i>tei:standOff</xd:i> textu. Nemá-li text <xd:i>tei:standOff</xd:i>, vytvoří ho před
    <xd:i>tei:text</xd:i> (TEI dovoluje <xd:i>tei:standOff</xd:i> a <xd:i>tei:facsimile</xd:i> v libovolném
    pořadí mezi <xd:i>tei:teiHeader</xd:i> a <xd:i>tei:text</xd:i>).</xd:p>
   <xd:p>Kopírované prvky se vytvoří znovu ve jmenném prostoru TEI bez prefixu a bez deklarací jmenných prostorů
    ze souborů rejstříků. Duplicitní hodnoty <xd:i>@xml:id</xd:i> (uvnitř rejstříků nebo mezi rejstříky
    a textem) ohlásí pomocí <xd:i>xsl:message</xd:i>, neřeší je.</xd:p>
  </xd:desc>
 </xd:doc>

 <xsl:output indent="yes" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The registers: a document whose root (any wrapper) holds the TEI documents of the registers
   (<xd:i>tei:TEI</xd:i> with <xd:i>tei:standOff</xd:i>).</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Rejstříky: dokument, jehož kořen (libovolný obal) obsahuje dokumenty TEI rejstříků
   (<xd:i>tei:TEI</xd:i> s <xd:i>tei:standOff</xd:i>).</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="registers" as="document-node()" required="yes" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The lists to embed, in the order of the registers.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Seznamy k vložení v pořadí rejstříků.</xd:p></xd:desc>
 </xd:doc>
 <xsl:variable name="lists" as="element()*" select="$registers//tei:TEI/tei:standOff/*" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The root of the text gets the lists; reports duplicate identifiers.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Kořen textu dostane seznamy; ohlásí duplicitní identifikátory.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="/tei:TEI">
  <xsl:variable name="register-ids" as="xs:string*" select="$lists//@xml:id ! string()" />
  <xsl:variable name="duplicates" as="xs:string*"
   select="distinct-values($register-ids[index-of($register-ids, .)[2]])" />
  <xsl:variable name="text-ids" as="xs:string*" select="(tei:teiHeader | tei:facsimile | tei:text)//@xml:id ! string()" />
  <xsl:variable name="clashes" as="xs:string*" select="distinct-values($register-ids[. = $text-ids])" />
  <xsl:if test="exists($duplicates)">
   <xsl:message>   WARNING: duplicate @xml:id in the registers: {string-join($duplicates, ', ')}</xsl:message>
  </xsl:if>
  <xsl:if test="exists($clashes)">
   <xsl:message>   WARNING: @xml:id of the registers already used in the text: {string-join($clashes, ', ')}</xsl:message>
  </xsl:if>
  <xsl:message>   embedding {count($lists)} lists with {count($lists/*)} entities</xsl:message>
  <xsl:copy>
   <xsl:apply-templates select="@*" />
   <xsl:choose>
    <xsl:when test="tei:standOff">
     <xsl:apply-templates select="node()" />
    </xsl:when>
    <xsl:when test="tei:text">
     <xsl:apply-templates select="tei:text/preceding-sibling::node()" />
     <standOff>
      <xsl:apply-templates select="$lists" mode="embed" />
     </standOff>
     <xsl:apply-templates select="tei:text, tei:text/following-sibling::node()" />
    </xsl:when>
    <xsl:otherwise>
     <xsl:apply-templates select="node()" />
     <standOff>
      <xsl:apply-templates select="$lists" mode="embed" />
     </standOff>
    </xsl:otherwise>
   </xsl:choose>
  </xsl:copy>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The lists are appended to the first existing <xd:i>tei:standOff</xd:i>.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Seznamy se připojí na konec prvního existujícího <xd:i>tei:standOff</xd:i>.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="/tei:TEI/tei:standOff[1]">
  <xsl:copy>
   <xsl:apply-templates select="@*, node()" />
   <xsl:apply-templates select="$lists" mode="embed" />
  </xsl:copy>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>A TEI element of a register is rebuilt without a prefix and without foreign namespace
   declarations.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Prvek TEI z rejstříku se vytvoří znovu bez prefixu a bez cizích deklarací jmenných
   prostorů.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="tei:*" mode="embed">
  <xsl:element name="{local-name()}" namespace="http://www.tei-c.org/ns/1.0">
   <xsl:apply-templates select="@*, node()" mode="embed" />
  </xsl:element>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Other nodes of a register are copied without unused namespace declarations.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Ostatní uzly z rejstříku se zkopírují bez nepoužitých deklarací jmenných prostorů.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="node() | @*" mode="embed">
  <xsl:copy copy-namespaces="no">
   <xsl:apply-templates select="@*, node()" mode="embed" />
  </xsl:copy>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Identity transformation of the text.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Identická transformace textu.</xd:p></xd:desc>
 </xd:doc>
 <xsl:mode on-no-match="shallow-copy" />

</xsl:stylesheet>
