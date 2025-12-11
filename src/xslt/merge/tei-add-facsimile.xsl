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
 
 <xsl:param name="image-directory-path" as="xs:string?" />
 <xsl:param name="facsimiles" as="element(tei:facsimile)" />
 
 <xsl:mode on-no-match="shallow-copy"/>
 <xsl:output method="xml" indent="yes" />
 
 <xsl:key name="graphics" match="tei:surface" use="@n" />
 
 <xsl:template match="tei:text">
  <xsl:copy-of select="$facsimiles" />
  <xsl:copy>
   <xsl:copy-of select="@*" />
    <xsl:apply-templates />
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:pb" mode="facsimile">
  <tei:graphic url="{if(empty($image-directory-path) or $image-directory-path='') then @facs else concat($image-directory-path, '/', @facs)}"/>
 </xsl:template>
 
 <xsl:template match="tei:pb">
  <xsl:variable name="page" select="@n"/>
  <xsl:variable name="surfaces" select="key('graphics', $page, $facsimiles)"/>
  <xsl:variable name="facs"  as="xs:string*">
   <xsl:for-each select="$surfaces">
    <xsl:variable name="surface" select="."/>
    <xsl:variable name="prefix" select="$surface/parent::tei:facsimile/@n"/>
    <xsl:variable name="id" select="replace($surface/tei:graphic[@source]/@source, '^(https://imagines.manuscriptorium.com/loris/|https://api.onb.ac.at/iiif/image/v3/)(.*)$', '$2')"/>
    <xsl:variable name="id" select="replace($id, '/full/full/0/default.jpg', '')"/>
    <xsl:variable name="id" select="$surface/tei:graphic[@type='online']/@xml:id"/>
    <xsl:value-of select="$prefix || ':' || $id"/>
   </xsl:for-each>
  </xsl:variable>
  <xsl:variable name="locals" as="xs:string*">
   <xsl:for-each select="$surfaces">
    <xsl:variable name="surface" select="."/>
    <xsl:variable name="prefix" select="$surface/parent::tei:facsimile/@n"/>
    <xsl:variable name="id" select="replace($surface/tei:graphic[@source]/@url, '^(../../facsimiles/misc.dec-2.lib-1/.[^/]*/)(.*)$', '$2')"/>
    <xsl:variable name="id" select="$surface/tei:graphic[@type='local']/@xml:id"/>
    <xsl:value-of select="'LOC-' || $prefix || ':' || $id"/>
   </xsl:for-each>
  </xsl:variable>
  <xsl:copy>
   <xsl:copy-of select="@* except @facs" />
   <xsl:attribute name="facs" select="string-join(($facs, $locals), ' ')" />
  </xsl:copy>
 </xsl:template>
 
</xsl:stylesheet>