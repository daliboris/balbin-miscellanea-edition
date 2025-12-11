<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs math xd tei"
 version="3.0">
 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> Jun 1, 2025</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 
 <xsl:strip-space elements="*"/>
 <xsl:mode on-no-match="shallow-copy"/>
 <xsl:output method="xml" indent="yes" />
 <xsl:variable name="equal-sign-regex" select="'(\s?=\s?)'"/>
 <xsl:variable name="dot-colon" select="'.: '"/>
 
 <xsl:template match="tei:hi[@rendition='white']" priority="2">
  <xsl:apply-templates />
 </xsl:template>
 
 <xsl:template match="tei:hi[ends-with(., ' ')][following-sibling::node()[1][self::text()[normalize-space() != '']]]">
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:value-of select="substring(., 1, string-length(.) - 1)"/>
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="text()[normalize-space() != ''][preceding-sibling::node()[1][self::tei:hi[ends-with(., ' ')]]]">
  <xsl:text> </xsl:text>
  <xsl:value-of select="." />
 </xsl:template>
 
 
 <xsl:template match="tei:note/tei:p/tei:hi[@rendition='italic'][matches(., $equal-sign-regex)]">
  <xsl:variable name="root" select="."/>
  <xsl:analyze-string select="." regex="{$equal-sign-regex}">
   <xsl:matching-substring>
     <tei:seg><xsl:value-of select="."/></tei:seg>
   </xsl:matching-substring>
   <xsl:non-matching-substring>
    <xsl:element name="tei:{$root/local-name()}" namespace="http://www.tei-c.org/ns/1.0">
     <xsl:copy-of select="$root/@*" />
     <xsl:value-of select="."/>
    </xsl:element>
   </xsl:non-matching-substring>
  </xsl:analyze-string>
 </xsl:template>
 
 <xsl:template match="tei:hi[normalize-space() = 'Bořivoje sv. Ludmila']">
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:value-of select="substring-before(., 'sv.')"/>
  </xsl:copy>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:value-of select="substring-after(., ' ')"/>
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:hi[normalize-space() = 'Švédska, Polska']">
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:value-of select="substring-before(., ',')"/>
  </xsl:copy>
  <tei:seg xml:space="preserve">, </tei:seg>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:value-of select="substring-after(., ', ')"/>
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:seg[ends-with(., 'Cit')][following-sibling::*[1][self::tei:hi[starts-with(., $dot-colon)]]]">
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:apply-templates />
   <xsl:value-of select="$dot-colon"/>
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:hi[starts-with(., $dot-colon)][preceding-sibling::*[1][self::tei:seg[ends-with(., 'Cit')]]]">
  <xsl:if test=". != $dot-colon">
   <xsl:copy>
    <xsl:copy-of select="@*" />
    <xsl:value-of select="substring-after(., $dot-colon)"/>
   </xsl:copy>     
  </xsl:if>
 </xsl:template>
 
 <xsl:template match="tei:hi[@rendition='bold']">
  <tei:seg>
   <xsl:copy-of select="@* except @rendition" />
   <xsl:apply-templates />
  </tei:seg>
 </xsl:template>
</xsl:stylesheet>