<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns:xml="http://www.w3.org/XML/1998/namespace"
 xmlns:map="http://www.w3.org/2005/xpath-functions/map" 
 exclude-result-prefixes="xs math xd tei map"
 version="3.0">
 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> Jun 2, 2025</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:param name="id-pictiure" select="'id000000'" />
 <xsl:param name="rendition" select="map { 'italic' : 'i', 'yellow' : 'yellow', 'bold' : 'b' }"></xsl:param>
 <xsl:mode on-no-match="shallow-copy"/>
 <xsl:output indent="yes" />
 
 <xsl:template match="tei:note">
  <xsl:variable name="id">
   <xsl:number level="any" />
  </xsl:variable>
  <tei:anchor xml:id="{format-number($id, $id-pictiure)}" type="note" />
 </xsl:template>
 
 <xsl:template match="tei:note" mode="standOff">
  <xsl:variable name="id">
   <xsl:number level="any" />
  </xsl:variable>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:attribute name="target" select="'#' || format-number($id, $id-pictiure)"/>
   <xsl:apply-templates />
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="@rendition">
  <xsl:if test="map:contains($rendition, .)">
   <xsl:attribute name="rend" select="$rendition(.)" /> 
  </xsl:if>
 </xsl:template>
 
 <xsl:template match="tei:text">
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:apply-templates />
  </xsl:copy>
  <tei:standOff>
   <tei:listAnnotation>
    <xsl:apply-templates select=".//tei:note" mode="standOff" />
   </tei:listAnnotation>
  </tei:standOff>
 </xsl:template>
 
  
</xsl:stylesheet>