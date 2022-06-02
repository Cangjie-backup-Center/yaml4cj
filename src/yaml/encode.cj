package yaml

// /*
//  * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
//  */

// /**
//  * @file
//  * This file is about yaml encode.
//  */
// package yaml

// from encoding import json.*
// from std import time.*

// /*
//  * jsonNumber is the interface of the encoding/json.Number datatype.
//  * Repeating the interface here avoids a dependency on encoding/json, and also
//  * supports other libraries like jsoniter, which use a similar datatype with
//  * the same interface. Detecting this interface is useful when dealing with 
//  * structures containing json.Number, which is a string under the hood. The
//  * encoder should prefer the use of Int64(), Float64() and string(), in that
//  * order, when encoding this type.
//  * @author changeden
//  * @since 0.28.4
//  */
// interface jsonNumber {

//     /*
//      * The Function is float64
//      *
//      * @return Type of Float64
//      * @since 0.28.4
//      */
//     func float64(): Float64

//     /*
//      * The Function is int64
//      *
//      * @return Type of Int64
//      * @since 0.28.4
//      */
//     func int64(): Int64

//     /*
//      * The Function is string
//      *
//      * @return Type of String
//      * @since 0.28.4
//      */
//     func string(): String
// }

// /*
//  * The class is Encoder
//  * @author changeden
//  * @since 0.28.4
//  */
// class encoder {
//     public var emitter: ?YamlEmitterT = None
//     public var event: ?YamlEventT = None
//     public var out: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
//     public var flow = false
//     public var doneInit = false

//     /*
//      * The Function is initialize
//      *
//      * @since 0.28.4
//      */
//     private func initialize() {
//         if (doneInit) {
//             return
//         }
//         event = yamlStreamStartEventInitialize(YamlUtf8Encoding)
//         emit()
//         doneInit = true
//     }

//     /*
//      * The Function is finish
//      *
//      * @since 0.28.4
//      */
//     public func finish() {
//         emitter.getOrThrow().openEnded = false
//         event = yamlStreamEndEventInitialize()
//         emit()
//     }

//     /*
//      * The Function is destroy
//      *
//      * @since 0.28.4
//      */
//     private func destroy() {
//         emitter = yamlEmitterDelete()
//     }

//     /*
//      * The Function is emit
//      *
//      * @since 0.28.4
//      */
//     private func emit() {
//         must(yamlEmitterEmit(emitter.getOrThrow(), event.getOrThrow()))
//     }

//     /*
//      * The Function is must
//      *
//      * @param ok of Bool
//      *
//      * @since 0.28.4
//      */
//     private func must(ok: Bool) {
//         if (!ok) {
//             var msg = emitter.getOrThrow().problem
//             if (msg == "") {
//                 msg = "unknown problem generating YAML content"
//             }
//             failf( msg)
//         }
//     }

//     /*
//      * The Function is marshalDoc
//      *
//      * @param tag of String
//      * @param input of Any
//      *
//      * @since 0.28.4
    
//      */
//     public func marshalDoc(tag: String, input: Any) {
//         initialize()
//         event = yamlDocumentStartEventInitialize(
//             YamlVersionDirectiveT(),
//             collection.ArrayList<YamlTagDirectiveT>(),
//             true
//         )
//         emit()
//         marshal(tag, input)
//         event = yamlDocumentEndEventInitialize(true)
//         emit()
//     }

//     /*
//      * The Function is marshal
//      *
//      * @param tag of String
//      * @param input of Any
//      *
//      * @since 0.28.4
//      */
//     private func marshal(tag: String, input: Any) {
//         // TODO
//     }

//     /*
//      * The Function is mapv
//      *
//      * @param tag of String
//      * @param input of JsonValue
//      *
//      * @since 0.28.4
//      */
//     private func mapv(tag: String, input: JsonValue) {
//         let m = input.asObject()
//         match (m) {
//             case None => ()
//             case Some(r) =>
//                 mappingv(tag, {
//                         let keys = r.getFields().keys()
//                         for (k in keys) {
//                             marshal("", k)
//                             marshal("", r.get(k))
//                         }
//                     })
//         }
//     }

//     /*
//      * The Function is itemsv
//      *
//      * @param tag of String
//      * @param input of JsonValue
//      *
//      * @since 0.28.4
//      */
//     private func itemsv(tag: String, input: JsonValue) {
//         let m = input.asArray()
//         match (m) {
//             case None => ()
//             case Some(r) =>
//                 mappingv(tag, {
//                         for (i in 0..r.size()) {
//                             marshal("", i)
//                             marshal("", r.get(i))
//                         }
//                     })
//         }
//     }

//     /*
//      * The Function is mappingv
//      *
//      * @param tag of String
//      * @param f of ()->Unit
//      *
//      * @since 0.28.4
//      */
//     private func mappingv(tag: String, f: () -> Unit) {
//         let implicit = tag == ""
//         let style = if (flow) {
//             flow = false
//             YamlFlowSequenceStyle
//         } else {
//             YamlBlockSequenceStyle
//         }
//         event = yamlMappingStartEventInitialize(
//             collection.ArrayList<UInt8>(),
//             collection.ArrayList<UInt8>(tag.toUtf8Array()),
//             implicit,
//             style
//         )
//         emit()
//         f()
//         event = yamlMappingEndEventInitialize()
//         emit()
//     }

//     /*
//      * The Function is staringv
//      *
//      * @param tag of String
//      * @param input of JsonValue
//      *
//      * @since 0.28.4
//      */
//     private func staringv(tag: String, input: JsonValue) {
//         let m = input.asString()
//         match (m) {
//             case None => ()
//             case Some(r) =>
//                 var canUsePlain = true
//                 let s = r.getValue()
//                 if (tag == "") {
//                     let (rtag, ok) = resolve("", s)
//                     canUsePlain = rtag == YamlStrTag && !isBase60Float(s)
//                 }
//                 let style = if (s.contains('\n')) {
//                     YamlLiteralScalarStyle
//                 } else if (canUsePlain) {
//                     YamlPlainScalarStyle
//                 } else {
//                     YamlDoubleQuotedScalarStyle
//                 }
//                 emitScalar(s, "", tag, style)
//         }
//     }

//     /*
//      * The Function is boolv
//      *
//      * @param tag of String
//      * @param input of JsonValue
//      *
//      * @since 0.28.4
//      */
//     private func boolv(tag: String, input: JsonValue) {
//         let m = input.asBool()
//         match (m) {
//             case None => ()
//             case Some(b) =>
//                 let s = if (b.getValue()) {
//                     "true"
//                 } else {
//                     "false"
//                 }
//                 emitScalar(s, "", tag, YamlPlainScalarStyle)
//         }
//     }

//     /*
//      * The Function is intv
//      *
//      * @param tag of String
//      * @param input of JsonValue
//      *
//      * @since 0.28.4
//      */
//     private func intv(tag: String, input: JsonValue) {
//         let m = input.asInt()
//         match (m) {
//             case None => ()
//             case Some(b) => emitScalar(b.toString(), "", tag, YamlPlainScalarStyle)
//         }
//     }

//     /*
//      * The Function is floatv
//      *
//      * @param tag of String
//      * @param input of JsonValue
//      *
//      * @since 0.28.4
//      */
//     private func floatv(tag: String, input: JsonValue) {
//         let m = input.asFloat()
//         match (m) {
//             case None => ()
//             case Some(b) => emitScalar(b.toString(), "", tag, YamlPlainScalarStyle)
//         }
//     }

//     /*
//      * The Function is emitScalar
//      *
//      * @param value of String
//      * @param anchor of String
//      * @param tag of String
//      * @param style of YamlScalarStyleT
//      *
//      * @since 0.28.4
//      */
//     private func emitScalar(value: String, anchor: String, tag: String, style: YamlScalarStyleT) {
//         let implicit = tag == ""
//         let (e, ok) = yamlScalarEventInitialize(
//             collection.ArrayList<UInt8>(anchor.toUtf8Array()),
//             collection.ArrayList<UInt8>(tag.toUtf8Array()),
//             collection.ArrayList<UInt8>(value.toUtf8Array()),
//             implicit,
//             implicit,
//             style
//         )
//         event = e
//         must(ok)
//         emit()
//     }
// }

// /*
//  * The Function is newEncoder
//  *
//  * @return Type of Encoder
//  * @since 0.28.4
//  */
// func newEncoder(): encoder {
//     let e = encoder()
//     let emitter = yamlEmitterInitialize()
//     e.emitter = emitter
//     yamlEmitterSetOutputString(emitter, e.out)
//     yamlEmitterSetUnicode(emitter, true)
//     e
// }

// /*
//  * The Function is newEncoderWithWriter
//  *
//  * @param w of io.StringStream
//  *
//  * @return Type of Encoder
//  * @since 0.28.4
//  */
// func newEncoderWithWriter(w: io.StringStream): encoder {
//     let e = encoder()
//     let emitter = yamlEmitterInitialize()
//     e.emitter = emitter
//     yamlEmitterSetOutputWriter(emitter, w)
//     yamlEmitterSetUnicode(emitter, true)
//     e
// }

// let base60float = Regex("^[-+]?[0-9][0-9_]*(?::[0-5]?[0-9])+(?:\\.[0-9_]*)?$")

// /*
//  * The Function is isBase60Float
//  *
//  * @param s of String
//  *
//  * @return Type of Bool
//  * @since 0.28.4
//  */
// func isBase60Float(s: String): Bool {
//     if (s == "") {
//         return false
//     }
//     let c = s.charAt(0)
//     if (!(c == '+' || c == '-' || c >= '0' && c <= '9') || s.contains(':')) {
//         return false
//     }

//     match (base60float.matcher(s).find()) {
//         case None => false
//         case Some(r) => true
//     }
// }
