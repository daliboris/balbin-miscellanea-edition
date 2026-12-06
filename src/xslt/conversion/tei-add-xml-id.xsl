<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns:xml="http://www.w3.org/XML/1998/namespace"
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
 
 <xsl:param name="starting-chapter" as="xs:integer" />
 
 <xsl:variable name="prefixes" select="map {
  'persName' : 'per',
  'persName.person' : 'per',
  'persName.noble' : 'noble',
  'placeName' : 'plc',
  'orgName' : 'org'
  }"/>
 
 <xsl:template match="tei:div">
  <xsl:variable name="id">
   <xsl:number from="tei:text" start-at="{$starting-chapter}" level="multiple" format="01" />
  </xsl:variable>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:attribute name="n" select="$id" />
   <xsl:attribute name="id" select="'div.' || $id" namespace="http://www.w3.org/XML/1998/namespace" />
   <xsl:apply-templates />
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:persName | tei:placeName | tei:orgName">
  
  <xsl:variable name="key" select="string-join((local-name(), @type), '.')"/>
  <xsl:variable name="type" select="@type"/>
  
  <xsl:variable name="root-names" select="('tei:p', 'tei:head')"/>
  
  <xsl:variable name="element-name" select="name()"/>
  <xsl:variable name="ctx" select="."/>
  <xsl:variable name="root-elment" select="$ctx/ancestor::*[name() = $root-names][1]"/>
  
  
  <xsl:variable name="level">
   <xsl:number count="tei:div" from="tei:text" start-at="{$starting-chapter}" level="multiple" format="01" />   
  </xsl:variable>
  
  <xsl:variable name="parent">
   <xsl:number from="tei:div" count="tei:p | tei:head" format="01" />
  </xsl:variable>
  
  <xsl:variable name="number" as="xs:string" use-when="true()">
   <xsl:choose>
    <xsl:when test="exists($type)">
     <xsl:number value="count($root-elment/descendant::*
      [name() = $element-name][@type=$type]
      [ancestor::*[name() = $root-names][1] is $root-elment]
      [. &lt;&lt; $ctx]) + 1" format="01"/>
    </xsl:when>
    <!--<xsl:when test="exists($type)">
     <xsl:number from="tei:p | tei:head" count="tei:persName[@type=$type]" 
      level="single" format="01" />
    </xsl:when>-->
    <!--<xsl:when test="$key = 'persName.noble'">
     <xsl:number from="tei:p | tei:head" count="tei:persName[@type=$type]" 
      level="single" format="01" />
    </xsl:when>
    <xsl:when test="$key = 'persName.person'">
     <xsl:number from="tei:p | tei:head" count="tei:persName[@type=$type]" 
      level="single" format="01" />
    </xsl:when>-->
    <xsl:otherwise>
<!--     <xsl:number from="tei:p | tei:head" level="single" format="01" />     -->
     <xsl:number value="count($root-elment/descendant::*
      [name() = $element-name]
      [ancestor::*[name() = $root-names] is $root-elment]
      [. &lt;&lt; $ctx]) + 1" format="01"/>
     <!--<xsl:number from="tei:p | tei:head" level="any" format="01" />-->     
    </xsl:otherwise>
   </xsl:choose>
  </xsl:variable>
  <xsl:variable name="number-int" as="xs:integer" use-when="false()">
   <xsl:variable name="local-name" select="local-name()"/>
   <xsl:choose>
    <xsl:when test="self::tei:persName">
     <xsl:value-of select="count(preceding-sibling::tei:persName[@type=$type]) + 1"/>
    </xsl:when>
    <xsl:otherwise>
     <xsl:value-of select="count(preceding-sibling::*[local-name() = $local-name]) + 1"/>
    </xsl:otherwise>
   </xsl:choose>
  </xsl:variable>
  <xsl:variable name="number" select="format-integer($number-int, '00')"  use-when="false()"/>
  
  <xsl:variable name="id" select="concat($prefixes?($key), '.div-', $level, '.p-', $parent, '.', $number)"/>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:attribute name="xml:id" select="$id" />
   <xsl:apply-templates />
  </xsl:copy>
 </xsl:template>
 
 <!-- old implementation -->
 <xsl:template match="tei:persName | tei:placeName | tei:orgName" use-when="false()">
  <xsl:variable name="key" select="string-join((local-name(), @type), '.')"/>
  <xsl:variable name="level">
   <xsl:number count="tei:div" from="tei:text" level="multiple" format="01" />   
  </xsl:variable>
  <xsl:variable name="parent">
   <xsl:number ></xsl:number>
  </xsl:variable>
  <xsl:variable name="number">
   <xsl:number level="multiple" format="01.01.01" />
  </xsl:variable>
  <xsl:variable name="id" select="concat($prefixes?($key), '.', $level, '.', $number)"/>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:attribute name="id" select="$id" namespace="http://www.w3.org/XML/1998/namespace" />
   <xsl:apply-templates />
  </xsl:copy>
 </xsl:template>
 
</xsl:stylesheet>