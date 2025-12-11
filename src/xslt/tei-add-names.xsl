<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs math xd tei"
 version="3.0">
 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> Jun 1, 2025</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:strip-space elements="*"/>
 <xsl:mode on-no-match="shallow-copy"/>
 <xsl:output method="xml" indent="yes" />
 
 <xsl:template match="tei:hi[tokenize(@rendition)=('darkGray')]">
  
  <xsl:call-template name="add-name-element">
   <xsl:with-param name="highlight" select="'darkGray'" />
   <xsl:with-param name="element-name" select="'placeName'" />
  </xsl:call-template>
  <!--<xsl:variable name="rendition" select="tokenize(@rendition)[. != 'darkGray']"/>
  <tei:placeName>
   <xsl:if test="exists($rendition)">
    <xsl:attribute name="rendition" select="$rendition" />
   </xsl:if>
   <xsl:apply-templates />
  </tei:placeName>-->
 </xsl:template>

 <xsl:template match="tei:hi[tokenize(@rendition)=('cyan')]">
  <xsl:call-template name="add-name-element">
   <xsl:with-param name="highlight" select="'cyan'" />
   <xsl:with-param name="element-name" select="'persName'" />
   <xsl:with-param name="type" select="'person'" />
  </xsl:call-template>
  
 <!-- <tei:persName>
   <xsl:apply-templates />
  </tei:persName>-->
 </xsl:template>
 
 <xsl:template match="tei:hi[tokenize(@rendition)=('red')]">
  <xsl:call-template name="add-name-element">
   <xsl:with-param name="highlight" select="'red'" />
   <xsl:with-param name="element-name" select="'persName'" />
   <xsl:with-param name="type" select="'noble'" />
  </xsl:call-template>
  
  <!-- <tei:persName>
   <xsl:apply-templates />
  </tei:persName>-->
 </xsl:template>
 
 <xsl:template match="tei:hi[tokenize(@rendition)=('darkYellow')]">
  <xsl:call-template name="add-name-element">
   <xsl:with-param name="highlight" select="'darkYellow'" />
   <xsl:with-param name="element-name" select="'orgName'" />
  </xsl:call-template>
  
  <!--<tei:orgName>
   <xsl:apply-templates />
  </tei:orgName>-->
 </xsl:template>
 
 <xsl:template name="add-name-element">
  <xsl:param name="highlight" as="xs:string" />
  <xsl:param name="element-name" as="xs:string" />
  <xsl:param name="type" as="xs:string?" />
  <xsl:variable name="rendition" select="tokenize(@rendition)[. != $highlight]"/>
  <xsl:element name="tei:{$element-name}" namespace="http://www.tei-c.org/ns/1.0">
   <xsl:if test="exists($rendition)">
    <xsl:attribute name="rendition" select="$rendition" />
   </xsl:if>
   <xsl:if test="exists($type)">
    <xsl:attribute name="type" select="$type" />
   </xsl:if>
   <xsl:apply-templates />
  </xsl:element>
  
 </xsl:template>
 
</xsl:stylesheet>