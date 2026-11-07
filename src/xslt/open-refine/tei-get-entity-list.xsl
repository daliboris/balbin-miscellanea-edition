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
 
 <xsl:param name="entity" as="xs:string" required="yes"/>

 
 <xsl:output method="text" omit-xml-declaration="yes" />
 <xsl:mode on-no-match="shallow-skip"/>
 <xsl:variable name="new-line" select="'&#xd;&#xa;'"/>
 
 <xsl:template match="item[type[. eq $entity]]/original | root/*[local-name() eq $entity]/item/original">
<xsl:value-of select="translate(., '()[]', '')"/>
<xsl:value-of select="$new-line"/>
<xsl:value-of select="$new-line"/> <!-- use 1 empty line to mitigate separate paragraph/sentence -->
 </xsl:template>
 
 
</xsl:stylesheet>