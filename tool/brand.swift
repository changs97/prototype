// 프로젝트 루트에서 swift tool/brand.swift 실행. 외부 패키지 없이 모든 배율을 다시 만든다.
import Foundation
import CoreGraphics
import CoreText
import ImageIO

let space = CGColorSpace(name: CGColorSpace.sRGB)!
func color(_ rgb: Int) -> CGColor {
    CGColor(colorSpace:space, components: [CGFloat(rgb >> 16)/255, CGFloat((rgb >> 8)&255)/255, CGFloat(rgb&255)/255, 1])!
}
func png(_ path:String, _ px:Int, opaque:Bool=true, draw:(CGContext)->Void) {
    let info:CGImageAlphaInfo = opaque ? .noneSkipLast : .premultipliedLast
    let c=CGContext(data:nil,width:px,height:px,bitsPerComponent:8,bytesPerRow:px*4,space:space,bitmapInfo:info.rawValue)!
    let scale=CGFloat(px)/100
    c.scaleBy(x:scale,y:scale)
    draw(c)
    let url=URL(fileURLWithPath:path)
    try! FileManager.default.createDirectory(at:url.deletingLastPathComponent(),withIntermediateDirectories:true)
    let dest=CGImageDestinationCreateWithURL(url as CFURL,"public.png" as CFString,1,nil)!
    CGImageDestinationAddImage(dest,c.makeImage()!,nil)
    precondition(CGImageDestinationFinalize(dest))
}

// 심볼의 좌표계는 100×100이다. 홈 로고의 둥근 십자가와 주조색을 유지한다.
func symbol(_ c:CGContext, size:CGFloat, centerY:CGFloat=50, sparkle:Bool=true, mono:Bool=false) {
    c.saveGState()
    defer{c.restoreGState()}
    c.translateBy(x:50-size/2,y:centerY-size/2)
    c.scaleBy(x:size/100,y:size/100)
    let cross=CGMutablePath()
    for rect in [CGRect(x:29,y:0,width:42,height:100),CGRect(x:0,y:29,width:100,height:42)] {
        cross.addRoundedRect(in:rect,cornerWidth:13,cornerHeight:13)
    }
    c.saveGState()
    c.addPath(cross)
    c.clip()
    let gradient=CGGradient(colorsSpace:space,colors:[color(0x409DFF),color(0x0866F6),color(0x0646D9)] as CFArray,locations:[0,0.55,1])!
    c.drawLinearGradient(gradient,start:CGPoint(x:33,y:100),end:CGPoint(x:67,y:0),options:[.drawsBeforeStartLocation,.drawsAfterEndLocation])
    c.restoreGState()
    if mono {c.setBlendMode(.clear)}
    c.setFillColor(color(0xffffff))
    for x in [CGFloat(36),64]{
        c.addPath(CGPath(roundedRect:CGRect(x:x-3.4,y:50,width:6.8,height:11),cornerWidth:3.4,cornerHeight:3.4,transform:nil))
        c.fillPath()
    }
    c.setStrokeColor(color(0xffffff))
    c.setLineCap(.round)
    c.setLineWidth(5.5)
    c.move(to:CGPoint(x:37,y:41))
    c.addCurve(to:CGPoint(x:63,y:41),control1:CGPoint(x:43,y:33),control2:CGPoint(x:57,y:33))
    c.strokePath()
    if sparkle {
        c.setBlendMode(.normal)
        c.translateBy(x:86,y:87)
        c.setFillColor(color(0x20C8BE))
        c.move(to:CGPoint(x:0,y:12))
        for _ in 0..<4 {
            c.addCurve(to:CGPoint(x:12,y:0),control1:CGPoint(x:2,y:4),control2:CGPoint(x:4,y:2))
            c.rotate(by: -.pi/2)
        }
        c.fillPath()
    }
}

let fontURL=URL(fileURLWithPath:"assets/fonts/Pretendard-ExtraBold.otf")
let font=CTFontCreateWithGraphicsFont(CGFont(CGDataProvider(url:fontURL as CFURL)!)!,10.4,nil,nil)
func splash(_ c:CGContext) {
    c.setFillColor(color(0xffffff))
    c.fill(CGRect(x:0,y:0,width:100,height:100))
    symbol(c,size:30,centerY:58)
    let attributes=[kCTFontAttributeName:font,kCTForegroundColorAttributeName:color(0x051C3A),kCTKernAttributeName:-0.45] as CFDictionary
    let line=CTLineCreateWithAttributedString(CFAttributedStringCreate(nil,"우리진료" as CFString,attributes))
    let bounds=CTLineGetBoundsWithOptions(line,.useGlyphPathBounds)
    c.textPosition=CGPoint(x:50-bounds.midX,y:31.5-bounds.midY)
    CTLineDraw(line,c)
}
func icon(_ c:CGContext) {
    c.setFillColor(color(0xF5FAFF))
    c.fill(CGRect(x:0,y:0,width:100,height:100))
    symbol(c,size:68)
}
func legacy(_ c:CGContext){
    c.addPath(CGPath(roundedRect:CGRect(x:3,y:3,width:94,height:94),cornerWidth:23,cornerHeight:23,transform:nil))
    c.clip()
    icon(c)
}
let ios="ios/Runner/Assets.xcassets"
let app="\(ios)/AppIcon.appiconset"
let entries=try! JSONSerialization.jsonObject(with:Data(contentsOf:URL(fileURLWithPath:"\(app)/Contents.json"))) as! [String:Any]
for entry in entries["images"] as! [[String:String]] {
    let points=Double(entry["size"]!.split(separator:"x")[0])!
    let scale=Double(entry["scale"]!.dropLast())!
    png("\(app)/"+entry["filename"]!,Int(points*scale),draw:icon)
}
for d in 1...3 {
    let suffix=d==1 ? "" : "@\(d)x"
    png("\(ios)/LaunchImage.imageset/LaunchImage\(suffix).png",288*d,draw:splash)
}
let res="android/app/src/main/res"
for (name,d) in [("mdpi",1.0),("hdpi",1.5),("xhdpi",2.0),("xxhdpi",3.0),("xxxhdpi",4.0)] {
    png("\(res)/mipmap-\(name)/ic_launcher.png",Int(48*d),opaque:false,draw:legacy)
    png("\(res)/drawable-\(name)/clinic_foreground.png",Int(108*d),opaque:false){symbol($0,size:48)}
    png("\(res)/drawable-\(name)/clinic_mono.png",Int(108*d),opaque:false){symbol($0,size:48,mono:true)}
    png("\(res)/drawable-\(name)/clinic_splash.png",Int(288*d),draw:splash)
}
for d in [192,512] {
    png("web/icons/Icon-\(d).png",d,draw:icon)
    png("web/icons/Icon-maskable-\(d).png",d){c in
        c.setFillColor(color(0xF5FAFF));c.fill(CGRect(x:0,y:0,width:100,height:100));symbol(c,size:60)
    }
}
png("web/favicon.png",48,opaque:false,draw:legacy)
png("web/splash.png",864,draw:splash)
png("docs/branding/icon.png",256,draw:icon)
png("docs/branding/splash.png",360,draw:splash)
