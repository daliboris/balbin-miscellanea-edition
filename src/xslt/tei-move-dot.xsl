<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs math xd tei"
 version="3.0">
 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> Jun 10, 2025</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:mode on-no-match="shallow-copy"/>
 <xsl:variable name="dot" select="'.'"/>
 
 
 <xsl:template match="tei:bibl[following-sibling::*[1][self::tei:seg[. = '.']]]">
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:apply-templates />
   <xsl:text>.</xsl:text>
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:seg[. = '.'][preceding-sibling::*[1][self::tei:bibl]]" />
 
 
 <xsl:template match="tei:persName[matches(., '[IVX]$')][following-sibling::*[1][starts-with(., $dot)]]">
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:apply-templates />
   <xsl:text>.</xsl:text>
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:*[starts-with(., $dot)][preceding-sibling::*[1][self::tei:persName[matches(., '[IVX]$')]]]">
  <xsl:choose>
   <xsl:when test=". = $dot" />
   <xsl:otherwise>
    <xsl:copy>
     <xsl:copy-of select="@*" />
     <xsl:value-of select="substring-after(., $dot)"/>
    </xsl:copy>
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 
</xsl:stylesheet>