<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 exclude-result-prefixes="#all"
 version="3.0">

 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> 2026-05-11</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:param name="wikidata-uri" as="xs:string" required="yes" />
 <xsl:mode on-no-match="shallow-copy"/>
 <xsl:output indent="yes" />
 <xsl:key name="item" match="item" use="original" />
 <xsl:key name="item" match="item" use="wikidata" />
 
 <xsl:template match="item">
  <xsl:variable name="type" select="parent::*/name()"/>
  <xsl:variable name="root" select="."/>
  <xsl:variable name="original" select="original"/>
  <xsl:variable name="wikidata" select="wikidata"/>
  <xsl:variable name="processed" select="key('item', ($original, $wikidata), doc($wikidata-uri))"/>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <type><xsl:value-of select="substring($type, 1, string-length($type) - 1)"/></type>
   <xsl:apply-templates>
    <xsl:with-param name="processed" select="$processed" />
   </xsl:apply-templates>
   <xsl:if test="empty($root/(wikidataID | wikidataURL))">
    <xsl:apply-templates select="$processed/(wikidataID | wikidataURL)" />
   </xsl:if>
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="order | id | url | original | context | wikidata">
  <xsl:copy-of select="." />
 </xsl:template>
 
 <xsl:template match="wikidataID | wikidataURL">
  <xsl:param name="processed" as="element(item)*" />
  <xsl:variable name="root" select="."/>
  <xsl:variable name="processed-values" select="$processed[1]/*[name() eq $root/name()][node()]"/>
  <xsl:choose>
   <xsl:when test="empty($processed-values)">
    <xsl:copy-of select="." />
   </xsl:when>
   <xsl:when test="count(distinct-values($processed/wikidataID)) eq 1">
    <xsl:copy-of select="$processed-values[1]" />
   </xsl:when>
   <xsl:otherwise>
    <xsl:copy>
     <xsl:value-of select="string-join(distinct-values($processed-values), '; ')"/>
    </xsl:copy>
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 
 <xsl:template match="viaf | nkcraut | cam | authorities | bibliography | note">
  <xsl:param name="processed" as="element(item)*" />
  <xsl:variable name="root" select="."/>
  <xsl:variable name="processed-values" select="$processed[1]/*[name() eq $root/name()][node()]"/>
  <xsl:choose>
   <xsl:when test="empty($processed-values)">
    <xsl:copy-of select="." />
   </xsl:when>
   <xsl:otherwise>
    <xsl:copy>
     <xsl:value-of select="string-join(distinct-values($processed-values) => replace('\s\r?\n', ' '), '; ')"/>
    </xsl:copy>
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 
</xsl:stylesheet>