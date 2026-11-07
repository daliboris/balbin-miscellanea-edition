<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:map="http://www.w3.org/2005/xpath-functions/map"
 xmlns:fn="http://www.w3.org/2005/xpath-functions"
 exclude-result-prefixes="#all"
 version="3.0">
 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> May 10, 2026</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:param name="type" as="xs:string" required="yes" />
 <xsl:mode on-no-match="shallow-skip"/>
 <xsl:output method="xml" indent="yes" />
 
 <xsl:import href="_open-refine-columns.xsl"/>
 
 <xsl:variable name="type-to-element" as="map(*)">
  <xsl:map xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
   <xsl:map-entry key="'instituce'" select="'organizations'"/>
   <xsl:map-entry key="'mista'" select="'places'"/>
   <xsl:map-entry key="'osoby'" select="'persons'"/>
   <xsl:map-entry key="'rody'" select="'noble-houses'"/>
  </xsl:map>  
 </xsl:variable>
 
 <xsl:template match="/">
  <root>
   <xsl:element name="{$type-to-element($type)}">
    <xsl:apply-templates select="/fn:map/fn:array[@key='rows']/*" />    
   </xsl:element>
  </root>
 </xsl:template>
 <xsl:template match="fn:array[@key='rows']/fn:map">
  <item>
   <xsl:apply-templates />
  </item>
 </xsl:template>
 
 <xsl:template match="fn:array/fn:map/*[@key]">
  <xsl:variable name="key" select="string(@key)"/>
  <xsl:element name="{$json-columns-to-xml($key)}"><xsl:value-of select="."/></xsl:element>
 </xsl:template>
 
</xsl:stylesheet>