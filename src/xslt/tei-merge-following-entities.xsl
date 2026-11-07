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
 
 <xsl:strip-space elements="*"/>
 <xsl:output indent="yes" />
 <xsl:mode on-no-match="shallow-copy"/>
 <xsl:mode on-no-match="shallow-copy" name="sub"/>
 
 <xsl:template match="tei:persName[let $type := @type return following-sibling::*[1][self::tei:persName[@type= $type]]]">
  <xsl:variable name="type" select="@type"/>
  <xsl:variable name="next" select="following-sibling::*[1][self::tei:persName[@type= $type]]"/>
  <xsl:copy>
   <xsl:copy-of select="@* except @rendition" />
   <xsl:choose>
    <xsl:when test="@rendition">
     <xsl:element name="tei:hi">
      <xsl:copy-of select="@rendition" />
      <xsl:apply-templates mode="sub" />
     </xsl:element>
     <xsl:apply-templates  select="$next" mode="sub"/>
    </xsl:when>
    <xsl:otherwise>
     <xsl:apply-templates mode="sub" />
     <xsl:apply-templates  select="$next" mode="sub"/>     
    </xsl:otherwise>
   </xsl:choose>
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:persName" mode="sub">
  <xsl:variable name="type" select="@type"/>
  <xsl:choose>
   <xsl:when test="@rendition">
    <xsl:element name="tei:hi">
     <xsl:copy-of select="@rendition" />
     <xsl:apply-templates  mode="#current"/>
    </xsl:element>
   </xsl:when>
   <xsl:otherwise>
    <xsl:apply-templates mode="#current" />
   </xsl:otherwise>
  </xsl:choose>
  <xsl:apply-templates  select="following-sibling::*[1][self::tei:persName[@type= $type]]" mode="#current"/>
 </xsl:template>
 
 <xsl:template match="tei:persName[let $type := @type return preceding-sibling::*[1][self::tei:persName[@type= $type]]]" />
 
 
</xsl:stylesheet>