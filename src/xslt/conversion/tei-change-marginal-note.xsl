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
   <xd:p><xd:b>Created on:</xd:b> 2025-06-18</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 

 <xsl:strip-space elements="*"/>
 <xsl:output indent="yes" />
 <xsl:mode on-no-match="shallow-copy" name="margin"/>
 <xsl:mode on-no-match="shallow-copy"/>
 
 <xsl:variable name="marg-label" select="'Marg.:'"/>
 
 <xsl:template match="tei:note[tei:p/tei:label[normalize-space() = $marg-label]]">
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:attribute name="place" select="'margin'" />
   <xsl:attribute name="type" select="'label'" />
   <xsl:apply-templates select="tei:p[tei:label[normalize-space() = $marg-label]]" mode="margin" />
  </xsl:copy>
  <xsl:if test="count(tei:p) gt 1">
   <xsl:copy>
    <xsl:copy-of select="@*" />
    <xsl:copy-of select="tei:p[tei:label[normalize-space() != $marg-label]]" />
   </xsl:copy>
  </xsl:if>
 </xsl:template>
 
 <xsl:template match="tei:label[normalize-space() = $marg-label]" mode="margin" />
 <xsl:template match="tei:p | tei:p/tei:seg" mode="margin">
  <xsl:apply-templates mode="#current" />
 </xsl:template>
 
</xsl:stylesheet>