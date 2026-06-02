package minim

import play.test.Order

package object tracer {

  implicit def fromRequestHeader(implicit
      header: Order
  ): Trace = {
    NoOpTrace
  }

  trait Trace
  object NoOpTrace extends Trace
}
