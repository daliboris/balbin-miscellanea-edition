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
   <xd:p><xd:b>Created on:</xd:b> 2025-06-19</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:param name="entities-directory" as="xs:string" required="yes" />
 <xsl:key name="item" match="tei:s" use="@n" />
 <xsl:mode on-no-match="shallow-copy"/>
 
 <xsl:template match="normalized | wikidata">
  <xsl:variable name="parent" select="parent::item/parent::*/local-name()"/>
  <xsl:choose>
   <xsl:when test="$parent = ('noble-houses', 'organizations')">
    <xsl:copy-of select="."/>
   </xsl:when>
   <xsl:otherwise>
    <xsl:variable name="order" select="parent::item/order"/>
    <xsl:variable name="entity" select="key('item', $order, doc(concat($entities-directory, '/', $parent, '.xml')))"/>
    <xsl:copy>
     <xsl:value-of select="$entity/@norm/string()"/>
    </xsl:copy>    
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 
 
</xsl:stylesheet>