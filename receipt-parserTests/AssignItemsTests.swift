import Testing
@testable import receipt_parser


struct AssignItemsTests {
    
    @Test func updatingAnItemKeepsAssignmentsAndOrder() {
        let session = SplitSession.empty
        let ken = Person(name: "Ken")
        var burger = ReceiptItem(name: "Turky Burger", price: d("12.00"))
        let fries = ReceiptItem(name: "Fries", price: d("4.00"))
        
        session.people = [ken]
        session.addItem(burger)
        session.addItem(fries)
        session.toggleItem(ken, on: burger)
        
        burger.name = "Turkey Burger"
        session.updateItem(burger)
        
        #expect(session.receipt.items.first?.name == "Turkey Burger")   // still first
        #expect(session.isAssigned(ken, on: burger))                    // still Ken's
    }
    
}
