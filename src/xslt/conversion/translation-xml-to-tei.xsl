<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns:fn="http://www.w3.org/2005/xpath-functions"
 xmlns:bxf="https://www.daliboris.cz/ns/xslt/balbin/functions"
 exclude-result-prefixes="xs math xd"
 version="3.0">
 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> Jun 11, 2024</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:param name="document-id" as="xs:string" required="yes" />
 <xsl:key name="get-footnote" use="@id" match="footnote" />
 <xsl:key name="get-comment" use="@id" match="comment" />
 
 <xsl:variable name="page-regex" select="'^s\.\s+(\d+)'"/>
 <xsl:variable name="head-regex" select="'^HLAVA\s+.*'"/>
 <xsl:variable name="nadpis-regex" select="'^\p{Lu}[\p{Lu}\p{P}\s]+'"/> <!-- velká písmena nebo interpunkce -->
 
 <xsl:strip-space elements="*"/>
 <xsl:output method="xml" indent="yes" />
 <xsl:mode on-no-match="shallow-copy"/>
 
 <xsl:template match="/">
  <tei:TEI>
   <xsl:copy-of select="doc(concat('../../data/', $document-id, '.xml'))/tei:TEI/tei:teiHeader"/>
   <tei:text>
    <xsl:apply-templates />
   </tei:text>
  </tei:TEI>
 </xsl:template>
 
 <xsl:template match="body">
  <tei:body>
   <xsl:apply-templates />
  </tei:body>
 </xsl:template>
 
 <xsl:template match="heading-1">
  <tei:head level="1"><xsl:apply-templates /></tei:head>
 </xsl:template>
 <xsl:template match="heading-2">
  <tei:head level="2"><xsl:apply-templates /></tei:head>
 </xsl:template>
 <xsl:template match="heading-3">
  <tei:head level="3"><xsl:apply-templates /></tei:head>
 </xsl:template>
 
 <xsl:template match="Mininadpis">
  <tei:head level="3"><xsl:apply-templates /></tei:head>
 </xsl:template>
 
 <xsl:template match="Citat">
  <tei:quote><xsl:apply-templates /></tei:quote>
 </xsl:template>
 
 <xsl:template match="Normální[matches(normalize-space(.), $page-regex)]" priority="2">
  <xsl:variable name="n" select="analyze-string(normalize-space(.), $page-regex)/*/fn:group[1]"/>
  <tei:pb n="{$n}" facs="resources/images/{fn:lower-case($document-id)}/{fn:format-integer($n, '00000000')}.jpg"/>
 </xsl:template>
 
 <xsl:template match="Normální">
  <tei:p><xsl:apply-templates /></tei:p>
 </xsl:template>
 
 <xsl:template match="Normální[@jc-val][matches(normalize-space(.), $nadpis-regex)]" priority="3" use-when="false()">
  <tei:head><xsl:apply-templates /></tei:head>
 </xsl:template>

 <xsl:template match="Normální[@jc-val]" priority="2">
  <tei:p rendition="{@jc-val}"><xsl:apply-templates /></tei:p>
 </xsl:template>
 
 <xsl:template match="body/*/text[@vertAlign-val='superscript'][footnoteReference] | footnote-reference[footnoteReference]" priority="2">
  <xsl:apply-templates />
 </xsl:template>
 
 <xd:doc>
  <xd:desc></xd:desc>
  <text xml:space="preserve" vertAlign-val="superscript" rtl-val="0"> </text>
  <text vertAlign-val="superscript">
   <footnoteReference id="10">11</footnoteReference>
  </text>
 </xd:doc>
 <xsl:template match="text[@vertAlign-val='superscript'][fn:normalize-space() = ''][following-sibling::*[1][self::text[@vertAlign-val='superscript'][footnoteReference]]]" />
 
 
<!-- <xsl:template match="text[@vertAlign-val='superscript'][not(node())]" />-->
 <xsl:template match="text[not(node())]" priority="2" />
 
 
 <xsl:template match="Normální/footnote_reference | Normální/text/footnoteReference | heading-1/text/footnoteReference | heading-2/text/footnoteReference |  heading-3/text/footnoteReference | body/*/footnote-reference/footnoteReference">
  <xsl:variable name="id" select="if(@id) then @id else normalize-space()"/>
  <xsl:apply-templates select="key('get-footnote', $id)" mode="note" />
 </xsl:template>
 
 <xsl:template match="Normální/footnote_reference">
  <xsl:variable name="id" select="if(@id) then @id else normalize-space()"/>
  <xsl:apply-templates select="key('get-footnote', $id)" mode="note" />
 </xsl:template>
 
 <xsl:template match="footnote" />
 
 <xsl:template match="footnote" mode="note">
  <tei:note>
   <xsl:apply-templates />
  </tei:note>
 </xsl:template>
 
 <xsl:template match="footnote-text">
  <tei:p><xsl:apply-templates /></tei:p>
 </xsl:template>
 
 <xsl:template match="footnote_text">
  <xsl:apply-templates />
 </xsl:template>
 
 
 <xsl:template match="footnote_text/footnote_reference | footnote-text/footnote-reference | footnote/Normální/footnote-reference[not(node())]" />
 
 <xsl:template match="footnote//text[not(@italic|@bold)] | text[not(@* except (@xml:space, @rtl-val, @lang-val))]">
  <tei:seg><xsl:apply-templates /></tei:seg>
 </xsl:template>
 
 <xsl:template match="comment-range[@type='start']">
  <tei:anchor xml:id="{bxf:get-comment-id(@id) || '-start'}" />
 </xsl:template>

 <xsl:template match="comment-range[@type='end']">
  <xsl:variable name="id" select="bxf:get-comment-id(@id)"/>
  <tei:app xml:id="{$id}" from="#{$id || '-start'}">
   <xsl:apply-templates select="key('get-comment', @id)" mode="comment" />
  </tei:app>
 </xsl:template>
 
 <xsl:template match="comment" />
 <xsl:template match="comment" mode="comment">
  <tei:note><xsl:apply-templates /></tei:note>
 </xsl:template>
 <xsl:template match="annotation-text">
  <xsl:apply-templates />
 </xsl:template>
 <xsl:template match="annotation-reference" />

 <xsl:template match="text[@italic] | kurziva">
  <tei:hi rendition="italic"><xsl:apply-templates /></tei:hi>
 </xsl:template>
 
 <xsl:template match="text[@bold] | tucne">
  <tei:hi rendition="bold"><xsl:apply-templates /></tei:hi>
 </xsl:template>
 
 <xsl:template match="text[@smallCaps]">
  <tei:hi rendition="smallCaps"><xsl:apply-templates /></tei:hi>
 </xsl:template>
 
 <xsl:template match="text[@highlight-val and @highlight-val!='green'][not(footnoteReference)]" priority="2">
  <tei:hi>
   <xsl:call-template name="add-rendition" />
   <xsl:apply-templates /></tei:hi>
 </xsl:template>
 
 <xsl:template name="add-rendition">
  <xsl:variable name="formating" select="for $at in @*[local-name() = ('italic', 'bold', 'smallCaps')] return $at/node-name()"/>
  <xsl:variable name="highligt" select="if(@highlight-val) then @highlight-val else ()"/>
  <xsl:if test="exists(($formating, $highligt))">
   <xsl:attribute name="rendition" select="(fn:string-join(($formating, $highligt), ' '))" />
  </xsl:if>
 </xsl:template>
 
 <xsl:template match="text" priority="0.25">
  <tei:seg>
   <xsl:copy-of select="@xml:space" />
   <xsl:call-template name="add-rendition" />
   <xsl:apply-templates />
  </tei:seg>
 </xsl:template>
 
 <xsl:template match="text[ends-with(., '[')]
  [following-sibling::*[1][self::
  text[@highlight-val='green'][matches(., '\d+\*?')]
  ]]" priority="2">
  <tei:seg><xsl:value-of select="substring(., 1, fn:string-length(.) - 1)"/></tei:seg>
 </xsl:template>

 <xsl:template match="text[starts-with(., ']')]
  [preceding-sibling::*[1][self::
  text[@highlight-val='green'][matches(., '\d+\*?')]
  ]]" priority="2">
  <tei:seg><xsl:value-of select="substring(., 2)"/></tei:seg>
 </xsl:template>
 

 <xsl:template match="text[. = '['][following-sibling::*[1][self::text[@highlight-val='green']]]" priority="3" />
 <xsl:template match="text[. = ']'][preceding-sibling::*[1][self::text[@highlight-val='green']]]" priority="3" />
 <xsl:template match="text[@highlight-val='green'][matches(., '\d+\*?')]" priority="2">
  <tei:pb n="{.}" />
 </xsl:template>
 
 <xsl:template match="tab">
  <tei:space unit="tab" quantity="1" />
 </xsl:template>
 
 <xsl:template match="lb">
  <tei:lb />
 </xsl:template>
 
 <xsl:template match="hyperlink">
  <xsl:variable name="target" select="normalize-space()"/>
  <tei:ref target="{$target}"><xsl:apply-templates /></tei:ref>
 </xsl:template>
 
 <xsl:template match="hyperlink/Hyperlink" />
 
 <xsl:template match="table | row | cell">
  <xsl:element name="tei:{name()}">
   <xsl:apply-templates />
  </xsl:element>
 </xsl:template>
 
 <xsl:function name="bxf:get-comment-id">
  <xsl:param name="id" as="xs:integer" />
  <xsl:value-of select="concat('comment-', format-number($id, '000'))"/>
 </xsl:function>
 
</xsl:stylesheet>