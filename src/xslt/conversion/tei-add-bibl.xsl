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
 
 <xsl:strip-space elements="*"/>
 <xsl:output indent="yes" />
 <xsl:mode on-no-match="shallow-copy"/>
 
 <xsl:variable name="cit-label" select="'Cit.:'"/>
 <xsl:variable name="equal-sign-label-regex" select="'\s?=\s?'"/>
 
 <xsl:template match="tei:note/tei:p
  [tei:label[normalize-space() = $cit-label]]
  [tei:label[matches(., $equal-sign-label-regex)]]
  ">
  <xsl:variable name="middle" select="tei:label[matches(., $equal-sign-label-regex)]"/>
  <xsl:variable name="label" select="tei:label[normalize-space() = $cit-label]"/>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:copy-of select="$label" />
   <tei:bibl resp="#bb"><xsl:apply-templates select="$middle/preceding-sibling::node() except $label" /></tei:bibl>
   <xsl:copy-of select="$middle" />
   <tei:bibl resp="#ed"><xsl:apply-templates select="$middle/following-sibling::node()" /></tei:bibl>
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:note/tei:p
  [tei:label[normalize-space() = $cit-label]]
  [not(tei:label[matches(., $equal-sign-label-regex)])]
  ">
  <xsl:variable name="label" select="tei:label[normalize-space() = $cit-label]"/>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:copy-of select="$label" />
   <tei:bibl resp="#bb"><xsl:apply-templates select="$label/following-sibling::node()" /></tei:bibl>
  </xsl:copy>
 </xsl:template>
 
</xsl:stylesheet>