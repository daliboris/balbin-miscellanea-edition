<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:fn="http://www.w3.org/2005/xpath-functions"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:array="http://www.w3.org/2005/xpath-functions/array"
  xmlns:tei="http://www.tei-c.org/ns/1.0"
  xmlns:bxs="https://balbin.nacr.cz/ns/balbin/xslt"
  xmlns="http://www.tei-c.org/ns/1.0"
  exclude-result-prefixes="#all">
 
  
  <xsl:param name="wikidata-base-url" as="xs:anyURI" select="xs:anyURI('https://www.wikidata.org/wiki')" />
  <xsl:param name="prefered-languages" as="xs:string*" select="('cs', 'pl', 'de', 'en')" />

  <xsl:mode on-no-match="shallow-skip"/>
  <xsl:mode on-no-match="shallow-skip" name="place"/>
  <xsl:mode on-no-match="shallow-skip" name="person"/>
  <xsl:mode on-no-match="shallow-skip" name="date"/>
  <xsl:mode on-no-match="shallow-skip" name="organization"/>
  
  <xsl:strip-space elements="*"/>

  <xsl:output method="xml" indent="yes" />

  <xsl:template match="/">
    <xsl:variable name="type" select="/fn:map/@entity-type"/>
    <xsl:variable name="element" as="xs:string">
      <xsl:choose>
        <xsl:when test="$type = ('person')">
          <xsl:value-of select="'person'" />
        </xsl:when>
        <xsl:when test="$type = ('noble')">
          <xsl:value-of select="'personGrp'" />
        </xsl:when>
        <xsl:when test="$type = ('place')">
          <xsl:value-of select="$type"/>
        </xsl:when>
        <xsl:when test="$type = ('organization')">
          <xsl:value-of select="'org'"/>
        </xsl:when>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="id" select="/fn:map/fn:map[@key='entities']/fn:map[1]/fn:string[@key='id']"/>
    <xsl:element name="{$element}" namespace="http://www.tei-c.org/ns/1.0">
      <xsl:attribute name="xml:id" select="'wikidata-' || $id" />
      <xsl:attribute name="xml:lang" select="'cs'" />
      <xsl:choose>
        <xsl:when test="$type = 'person'">
          <xsl:apply-templates mode="person" />    
        </xsl:when>
        <xsl:when test="$type = 'noble'">
          <xsl:apply-templates mode="person" />    
        </xsl:when>
        <xsl:when test="$type = 'place'">
          <xsl:apply-templates mode="place" /> 
          <!-- TODO
            <country>Czechia</country>
            <region>Pardubický</region>
          -->
        </xsl:when>
        <xsl:when test="$type = 'organization'">
          <xsl:apply-templates mode="organization" />    
        </xsl:when>
      </xsl:choose>
      <ptr type="Wikidata" target="https://www.wikidata.org/wiki/{$id}" />
    </xsl:element>
    
  </xsl:template>
  
  <xsl:template match="fn:map[@key='labels']" mode="place">
    <xsl:variable name="item" select="bxs:get-preferred-item(fn:map[@key=$prefered-languages], $prefered-languages)"/>
    <xsl:if test="exists($item)">
      <placeName xml:lang="{$item/@key}" type="main"><xsl:value-of select="$item/fn:string[@key='value']"/></placeName>
      <placeName xml:lang="{$item/@key}" type="sort"><xsl:value-of select="$item/fn:string[@key='value']"/></placeName>      
    </xsl:if>
  </xsl:template>
  
  <xsl:template match="fn:map[@key='labels']" mode="organization">
    <xsl:variable name="item" select="bxs:get-preferred-item(fn:map[@key=$prefered-languages], $prefered-languages)"/>
    <xsl:if test="exists($item)">
      <orgName xml:lang="{$item/@key}" type="main"><xsl:value-of select="$item/fn:string[@key='value']"/></orgName>
      <orgName xml:lang="{$item/@key}" type="sort"><xsl:value-of select="$item/fn:string[@key='value']"/></orgName>      
    </xsl:if>
  </xsl:template>
  
  <xsl:template match="fn:map[@key='descriptions']" mode="place organization">
    <xsl:variable name="item" select="bxs:get-preferred-item(fn:map[@key=$prefered-languages], $prefered-languages)"/>
    <xsl:if test="exists($item)">
      <note xml:lang="{$item/@key}"><xsl:value-of select="$item/fn:string[@key='value']"/></note>      
    </xsl:if>
  </xsl:template>
  
  <xsl:template match="fn:array[@key='P625']/fn:map[1]/fn:map[@key='mainsnak']/fn:map[@key='datavalue']/fn:map[@key='value']" mode="place organization">
    <location>
      <geo><xsl:value-of select="fn:number[@key='latitude']"/><xsl:text> </xsl:text><xsl:value-of select="fn:number[@key='longitude']"/> </geo>
    </location>
  </xsl:template> 


  <xsl:template match="fn:map[@key='labels']" mode="person">
    <xsl:variable name="item" select="bxs:get-preferred-item(fn:map[@key=$prefered-languages], $prefered-languages)"/>
    <xsl:if test="exists($item)">
      <persName xml:lang="{$item/@key}" type="main"><xsl:value-of select="$item/fn:string[@key='value']"/></persName>
      <persName xml:lang="{$item/@key}" type="sort"><xsl:value-of select="$item/fn:string[@key='value']"/></persName>
    </xsl:if>
  </xsl:template>
  
  <xsl:template match="fn:map[@key='aliases']/fn:array[@key='cs']/fn:map" mode="person">
    <persName type="variant"><xsl:value-of select="fn:string[@key='value']"/></persName>
  </xsl:template>
  
  <xsl:template match="fn:map[@key='aliases']/fn:array[@key='cs']/fn:map" mode="organization">
    <orgName type="variant"><xsl:value-of select="fn:string[@key='value']"/></orgName>
  </xsl:template>
  
  <xsl:template match="fn:map[@key='descriptions']" mode="person">
    <xsl:variable name="item" select="bxs:get-preferred-item(fn:map[@key=$prefered-languages], $prefered-languages)"/>
    <xsl:if test="exists($item)">
      <note xml:lang="{$item/@key}" type="bio"><xsl:value-of select="$item/fn:string[@key='value']"/></note>
    </xsl:if>
  </xsl:template>
  
  <xsl:template match="fn:array[@key='P569']" mode="person">
    <birth>
      <xsl:apply-templates select="fn:map[1]/fn:map[@key='mainsnak']/fn:map[@key='datavalue']/fn:map[@key='value']" mode="date" />
    </birth>
  </xsl:template>
  
  <xsl:template match="fn:array[@key='P570']" mode="person">
    <death>
      <xsl:apply-templates select="fn:map[1]/fn:map[@key='mainsnak']/fn:map[@key='datavalue']/fn:map[@key='value']" mode="date" />
    </death>
  </xsl:template>
  
  <xsl:template match="fn:string[@key='time']" mode="date">
    <xsl:variable name="when" select="substring-before(., 'T') => translate('+', '') => replace('-00', '')"/>
    <date><xsl:value-of select="$when"/></date>
  </xsl:template>

  <xsl:template match="fn:map[@key='sitelinks']/fn:map[@key=('cswiki', 'plwiki')][1]" mode="#all">
    <ptr type="Wikipedie" target="{fn:string[@key='url']}" />
  </xsl:template>
  
  <!-- P691 = NK ČR AUT
  https://aleph.nkp.cz/F/?func=find-c&local_base=aut&ccl_term=ica=ge307074
  <array key="P691">
     <map>
        <map key="mainsnak">
           <string key="snaktype">value</string>
           <string key="property">P691</string>
           <map key="datavalue">
              <string key="value">ge307074</string>
              <string key="type">string</string>
           </map>
           <string key="datatype">external-id</string>
        </map>
     </map>
  </array>
  -->
  
  <xsl:template match="fn:array[@key='P691']/fn:map[1]/fn:map[@key='mainsnak']/fn:map[@key='datavalue']" mode="#all">
    <xsl:variable name="id" select="fn:string[@key='value']"/>
    <ptr type="NKČR-AUT" target="https://aleph.nkp.cz/F/?func=find-c&amp;local_base=aut&amp;ccl_term=ica={$id}" />
  </xsl:template>
  
  <xsl:template match="fn:array[@key='P9037']/fn:map[1]/fn:map[@key='mainsnak']/fn:map[@key='datavalue']" mode="#all">
    <xsl:variable name="id" select="fn:string[@key='value']"/>
    <ptr type="BDČZ" target="https://biblio.hiu.cas.cz/records/{$id}" />
  </xsl:template>
  

  <xsl:function name="bxs:get-preferred-item" as="element()?">
    <xsl:param name="items" as="element()*" />
    <xsl:param name="preferences" as="xs:string*" />
    <xsl:choose>
      <xsl:when test="empty($items)">
        <xsl:copy-of select="$items" />
      </xsl:when>
      <xsl:otherwise>
        <xsl:copy-of select="sort($items, (), 
          function($item) {index-of($preferences, $item/@key)})[1]"/>
      </xsl:otherwise>
    </xsl:choose>
    
  </xsl:function>

</xsl:stylesheet>