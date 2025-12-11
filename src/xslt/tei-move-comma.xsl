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
 <xsl:variable name="comma" select="', '"/>
 
 <xsl:template match="tei:persName[ends-with(., $comma)]">
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:value-of select="substring(., 1, string-length(.) - string-length($comma))"/>
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:*[preceding-sibling::*[1][self::tei:persName[ends-with(., $comma)]]]">
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:value-of select="$comma"/>
   <xsl:apply-templates />
  </xsl:copy>
 </xsl:template>
 
</xsl:stylesheet>