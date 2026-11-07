<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs math xd tei"
 version="3.0">

 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> 2026-04-06</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:param name="items" as="element(bne:item)*" required="yes" />
 
 <xsl:variable name="ids" select="$items/@id"/>
 
 <xsl:mode on-no-match="shallow-copy"/>
 
 <xsl:template match="tei:*[@xml:id = $ids]">
  <xsl:variable name="id" select="@xml:id"/>
  <xsl:variable name="item" select="$items[@id = $id]"/>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:copy-of select="$item/@key" />
   <xsl:apply-templates />
  </xsl:copy>    
 </xsl:template>
 
 
</xsl:stylesheet>