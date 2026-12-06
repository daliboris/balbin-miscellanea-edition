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
 
 <xsl:param name="names-delimiter-regex">\s[–ψ+]\s?</xsl:param>
 <xsl:mode on-no-match="shallow-copy"/>
 
 <xsl:template match="tei:persName[matches(., $names-delimiter-regex)]">
  <xsl:variable name="root" select="."/>
  <xsl:analyze-string select="$root" regex="{$names-delimiter-regex}">
   <xsl:matching-substring>
    <xsl:value-of select="."/>
   </xsl:matching-substring>
   <xsl:non-matching-substring>
    <xsl:element name="{$root/name()}" namespace="http://www.tei-c.org/ns/1.0">
     <xsl:copy-of select="$root/@*" />
     <xsl:value-of select="."/>
    </xsl:element>
   </xsl:non-matching-substring>
  </xsl:analyze-string>
 </xsl:template>
 
</xsl:stylesheet>