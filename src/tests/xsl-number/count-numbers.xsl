<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 exclude-result-prefixes="xs math xd"
 version="3.0">
 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> Sep 13, 2026</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:mode on-no-match="shallow-copy"/>
 <xsl:mode on-no-match="shallow-skip" name="tei"/>

 <xsl:strip-space elements="*"/>
 <xsl:output indent="yes" />
 
 <xsl:template match="item">
  <xsl:variable name="type" select="@type"/>
  <xsl:variable name="count">
   <xsl:value-of select="count(preceding-sibling::item[@type=$type]) + 1"/>
  </xsl:variable>
  <xsl:variable name="number-type">
   <xsl:number count="item[@type=$type]" from="p" level="any" />
  </xsl:variable>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:attribute name="count" select="$count" />
   <xsl:attribute name="number-type" select="$number-type" />
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:p">
  <xsl:copy>
   <xsl:apply-templates mode="tei" />
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:placeName | tei:orgName" mode="tei" priority="2">
  <xsl:variable name="root-names" select="('tei:p', 'tei:head')"/>

  <xsl:variable name="element-name" select="name()"/>
  <xsl:variable name="ctx" select="."/>
  <xsl:variable name="root-elment" select="$ctx/ancestor::*[name() = $root-names][1]"/>

  <xsl:variable name="preceding" select="count($root-elment/descendant::*
   [name() = $element-name]
   [ancestor::*[name() = $root-names] is $root-elment]
   [. &lt;&lt; $ctx]) + 1" />
  <xsl:variable name="count">
   
   <xsl:number value="count($root-elment/descendant::*
    [name() = $element-name]
    [ancestor::*[name() = $root-names] is $root-elment]
    [. &lt;&lt; $ctx]) + 1" format="01"/>
  </xsl:variable>
  
  <xsl:variable name="single">
   <xsl:number level="single" format="01" />  
  </xsl:variable>
  <xsl:variable name="number">
   <xsl:number from="tei:p" level="single" format="01" />  
  </xsl:variable>
  <xsl:variable name="any">
   <xsl:number level="any" format="01" />  
  </xsl:variable>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:attribute name="count" select="$count" />
   <xsl:attribute name="preceding" select="$preceding" />
   <!--<xsl:attribute name="n" select="$number" />
   <xsl:attribute name="preceding" select="$preceding" />
   <xsl:attribute name="single" select="$single" />
   <xsl:attribute name="any" select="$any" />-->
   <xsl:apply-templates mode="#current" />
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:app" mode="tei">
  <xsl:copy-of select="." />
 </xsl:template>
 
 <xsl:template match="tei:orgName/text() | tei:placeName/text()" mode="tei">
  <xsl:value-of select="."/>
 </xsl:template>
 
 <xsl:template match="tei:persName | tei:orgName" mode="tei">
  <xsl:variable name="type" select="@type"/>
  <xsl:variable name="count" as="xs:integer">
   <xsl:choose>
    <xsl:when test="empty($type)">
     <xsl:value-of select="count(preceding-sibling::*[local-name() = local-name(*)]) + 1"/>
    </xsl:when>
    <xsl:otherwise>
     <xsl:value-of select="count(preceding-sibling::tei:persName[@type=$type]) + 1"/>
    </xsl:otherwise>
   </xsl:choose>
  </xsl:variable>
  <xsl:variable name="number-type" as="xs:string">
   <xsl:choose>
    <xsl:when test="empty($type)">
     <xsl:number from="tei:p" level="any" />  
    </xsl:when>
    <xsl:otherwise>
     <xsl:number count="tei:persName[@type=$type]" from="tei:p" level="any" format="01" />  
    </xsl:otherwise>
   </xsl:choose>
  </xsl:variable>
  <xsl:variable name="number-integer">
   <xsl:choose>
    <xsl:when test="empty($type)">
     <xsl:number from="tei:p" level="any" />  
    </xsl:when>
    <xsl:otherwise>
     <xsl:number count="tei:persName[@type=$type]" from="tei:p" level="any" />  
    </xsl:otherwise>
   </xsl:choose>
  </xsl:variable>
  <xsl:copy>
   <xsl:attribute name="count" select="$count" />
   <xsl:attribute name="number-integer" select="$number-integer" />
   <xsl:attribute name="number-type" select="$number-type" />
   <xsl:copy-of select="@*" />
   <xsl:apply-templates />
  </xsl:copy>
 </xsl:template>
 
</xsl:stylesheet>