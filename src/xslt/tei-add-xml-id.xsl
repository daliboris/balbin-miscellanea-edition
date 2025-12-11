<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns:xml="http://www.w3.org/XML/1998/namespace"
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
 
 <xsl:variable name="prefixes" select="map {
  'persName' : 'per',
  'persName.person' : 'per',
  'persName.noble' : 'noble',
  'placeName' : 'plc',
  'orgName' : 'org'
  }"/>
 
 <xsl:template match="tei:div">
  <xsl:variable name="id">
   <xsl:number from="tei:text" level="multiple" format="01" />
  </xsl:variable>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:attribute name="n" select="$id" />
   <xsl:attribute name="id" select="'div.' || $id" namespace="http://www.w3.org/XML/1998/namespace" />
   <xsl:apply-templates />
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:persName | tei:placeName | tei:orgName">
  <xsl:variable name="key" select="string-join((local-name(), @type), '.')"/>
  <xsl:variable name="level">
   <xsl:number count="tei:div" from="tei:text" level="multiple" format="01" />   
  </xsl:variable>
  <xsl:variable name="number">
   <xsl:number from="tei:div" level="any" format="01" />
  </xsl:variable>
  <xsl:variable name="id" select="concat($prefixes?($key), '.', $level, '.', $number)"/>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:attribute name="id" select="$id" namespace="http://www.w3.org/XML/1998/namespace" />
   <xsl:apply-templates />
  </xsl:copy>
 </xsl:template>
 
</xsl:stylesheet>