package minim

import _root_.play.test.Order
import minim.tracer.Trace

class TraceLogger {

  def currentTrace(implicit request: Order): minim.tracer.Trace =
    implicitly[Trace]

}
