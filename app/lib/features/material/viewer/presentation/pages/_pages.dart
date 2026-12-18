import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/link.dart';

import 'web_pdf_source.dart';
import 'web_pdf_view_stub.dart' if (dart.library.html) 'web_pdf_view_web.dart';

part 'pdf_viewer_page.dart';
