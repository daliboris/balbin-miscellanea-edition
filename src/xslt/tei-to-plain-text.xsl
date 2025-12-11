<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:math="http://www.w3.org/2005/xpath-functions/math"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  xmlns:tei="http://www.tei-c.org/ns/1.0"
  exclude-result-prefixes="#all"
  version="3.0">
  <xd:doc scope="stylesheet">
    <xd:desc>
      <xd:p><xd:b>Created on:</xd:b> Nov 30, 2025</xd:p>
      <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
      <xd:p></xd:p>
    </xd:desc>
  </xd:doc>
  
  <xsl:variable name="new-line" select="'&#xd;&#xa;'"/>
  <xsl:output method="text" />
  <xsl:mode on-no-match="shallow-copy"  />
  <xsl:strip-space elements="*"/>
  
  <xsl:template match="/">
    <xsl:apply-templates select=".//tei:text/tei:body" />
  </xsl:template>
  <xsl:template match="tei:div">
    <xsl:apply-templates />
  </xsl:template>
  
  <xsl:template match="tei:p | tei:head | tei:table">
    <xsl:variable name="text">
      <xsl:apply-templates />
    </xsl:variable>
    
    <xsl:variable name="clean-text" select="string-join(normalize-space($text) ! replace(., '\s(\p{Po})', '$1') ! replace(., '[\(\[]\s', '$1') ! replace(., '\s([\)\]])', '$1'), ' ')"/>

    <xsl:value-of select="replace($clean-text, '\s+', $new-line) || $new-line"/>
  </xsl:template>
  
  <xsl:template match="tei:note | tei:app" />
  
  <xsl:template match="tei:pb">
    <xsl:value-of select="'[' || @n ||'] '"/>
  </xsl:template>
  
</xsl:stylesheet>