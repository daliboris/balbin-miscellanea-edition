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
   <xd:p><xd:b>Created on:</xd:b> Jun 10, 2025</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 <xsl:mode on-no-match="shallow-copy"/>
 <xsl:mode on-no-match="shallow-copy" name="content"/>
 <xsl:output indent="yes" />
 
 <xsl:template match="*[tei:seg|tei:hi]" mode="#all">
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:for-each-group select="*" group-adjacent="if(self::tei:seg) then 'seg' else if(self::tei:hi[@rendition]) then @rendition else '-'">
    <xsl:choose>
     <xsl:when test="current-grouping-key() = '-'">
      <xsl:apply-templates select="current-group()" mode="content" />
     </xsl:when>
     <xsl:otherwise>
      <xsl:variable name="root" select="current-group()[1]"/>
      <xsl:element name="tei:{$root/local-name()}" namespace="http://www.tei-c.org/ns/1.0">
       <xsl:copy-of select="$root/@*" />
       <xsl:apply-templates select="current-group()" mode="content" />
      </xsl:element>
     </xsl:otherwise>
    </xsl:choose>
   </xsl:for-each-group>
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:seg | tei:hi[@rendition]" mode="content">
  <xsl:apply-templates />
 </xsl:template>
 
</xsl:stylesheet>