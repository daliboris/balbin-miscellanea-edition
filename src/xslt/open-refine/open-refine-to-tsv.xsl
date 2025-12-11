<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:map="http://www.w3.org/2005/xpath-functions/map" 
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs math xd tei"
 version="3.0">

 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> 2025-06-19</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 
 <xsl:variable name="new-line" select="'&#xd;&#xa;'"/>
 <xsl:variable name="tab" select="'&#x9;'"/>
 <xsl:variable name="columns" select="map {
  'order' : 'Pořadí',
  'id' : 'ID',
  'url' : 'Edice',
  'original' : 'Originál',
  'context' : 'Kontext',
  'wikidata' : 'Wikidata',
  'viaf' : 'VIAF',
  'nkcraut' : 'NK ČR AUT',
  'cam' : 'CAM',
  'authorities' : 'Další autority',
  'bibliography' : 'Literatura'
  }"/>
 <xsl:variable name="colum-names" select="('Pořadí', 'ID', 'Edice', 'Originál', 'Kontext', 'Wikidata', 'VIAF', 'NK ČR AUT', 'CAM', 'Další autority', 'Literatura' )"/>
 <xsl:variable name="element-names" select="map:keys($columns)"/>
 <xsl:mode on-no-match="shallow-skip"/>
 
 <xsl:output method="text" omit-xml-declaration="yes" />
 
 <xsl:template match="/*">
  <xsl:value-of select="string-join( $colum-names, $tab)"/>
  <xsl:value-of select="$new-line"/>
  <xsl:apply-templates select="//item" />
 </xsl:template>
 
 <xsl:template match="item">
  <xsl:apply-templates select="*[local-name() = $element-names]" />
<xsl:value-of select="$new-line"/>
 </xsl:template>
 
 <xsl:template match="item/*[local-name() = $element-names]">
  <xsl:choose>
   <xsl:when test="position() = last()">
    <xsl:value-of select="."/>
   </xsl:when>
   <xsl:otherwise>
    <xsl:value-of select="concat(., $tab)"/>
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 
</xsl:stylesheet>