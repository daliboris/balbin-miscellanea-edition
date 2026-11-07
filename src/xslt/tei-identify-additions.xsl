<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="#all"
 version="3.0">

 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> 2026-05-09</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:variable name="add-regex">\[.[^\]]*\]</xsl:variable>
 <xsl:output indent="yes" />
 <xsl:mode on-no-match="shallow-copy"/>
 
 <xsl:template match="tei:seg[not(*)][matches(., $add-regex)]">
  <xsl:variable name="root" select="."/>
  <xsl:analyze-string select="." regex="{$add-regex}">
   <xsl:matching-substring>
    <supplied><xsl:value-of select="translate(., '[]', '')"/></supplied>
   </xsl:matching-substring>
   <xsl:non-matching-substring>
    <xsl:element name="{$root/local-name()}" namespace="http://www.tei-c.org/ns/1.0">
     <xsl:copy-of select="$root/@*" />
     <xsl:if test="starts-with(., ' ') or ends-with(., ' ')">
      <xsl:attribute name="xml:space" select="'preserve'" />
     </xsl:if>
     <xsl:copy-of select="." />
    </xsl:element>
   </xsl:non-matching-substring>
  </xsl:analyze-string>
 </xsl:template>
 
 <xsl:template match="tei:note[not(*)][matches(., $add-regex)] | tei:hi[not(*)][matches(., $add-regex)]">
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:analyze-string select="." regex="{$add-regex}">
    <xsl:matching-substring>
     <supplied><xsl:value-of select="translate(., '[]', '')"/></supplied>
    </xsl:matching-substring>
    <xsl:non-matching-substring>
     <xsl:value-of select="."/>
    </xsl:non-matching-substring>
   </xsl:analyze-string>
  </xsl:copy>  
 </xsl:template>
 
 
 
</xsl:stylesheet>