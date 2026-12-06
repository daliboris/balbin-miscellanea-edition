<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:xml="http://www.w3.org/XML/1998/namespace"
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
 
 <xsl:param name="page-file-regex" as="xs:string" />
 <xsl:param name="page-file-suffix" as="xs:string" />
 <xsl:param name="page-file-mask" as="xs:string" />
 <xsl:param name="page-placeholder" as="xs:string" />
 <xsl:param name="pb-n-regex" as="xs:string" />
 <xsl:param name="pb-n-suffix-regex" as="xs:string" />

 <xsl:mode on-no-match="shallow-copy"/>
 
 <xsl:template match="tei:pb[@n[matches(., $pb-n-regex)]]">
  <xsl:variable name="old-number" select="replace(@n, $pb-n-regex, '$1')"/>
  <xsl:variable name="old-int" select="xs:integer($old-number)"/>
  <xsl:variable name="suffix" select="replace(@n, $pb-n-regex, '$2') => replace($pb-n-suffix-regex, $page-file-suffix)"/>
  <xsl:variable name="picture" select="'0000'" />
  <xsl:variable name="new-number" select="format-integer($old-int, $picture)"/>
  <xsl:variable name="file-id" select="replace($page-file-mask, $page-placeholder, $new-number || $suffix) => replace('\.\w+$', '')"/>
  <xsl:variable name="file-name" select="replace($page-file-mask, $page-placeholder, $new-number || $suffix)"/>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:attribute name="id" select="$file-id" namespace="http://www.w3.org/XML/1998/namespace" />
   <xsl:attribute name="facs" select="$file-name" />
  </xsl:copy>
 </xsl:template>
 
</xsl:stylesheet>