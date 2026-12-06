<?xml version="1.0" encoding="UTF-8"?>
<!-- TODO: not used by any pipeline (step bcl:translation-xml-to-tei uses tei-remove-empty-elements.xsl).
  Kept for now (2026-12-06); remove it, or add it to the conversion chain, after checking whether empty
  tei:seg elements still occur in the output. -->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs math xd"
 version="3.0">
 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> Jun 10, 2025</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:mode on-no-match="shallow-copy"/>
 
 <xsl:template match="*[last()][self::tei:*[not(node())]]" />
 
</xsl:stylesheet>